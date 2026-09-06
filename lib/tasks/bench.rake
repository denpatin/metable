namespace(:metable) do
  desc("Compare flexible and materialized storage on N generated records (default 5000); nothing is kept")
  task(:bench, [:n] => :environment) do |_, args|
    n = (args[:n] || 5000).to_i
    clock = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }
    timed = -> (times = 1, &work) {
      started = clock.call
      times.times(&work)
      ((clock.call - started) * 1000 / times).round(1)
    }
    ActiveRecord::Base.transaction do
      table = MetaTable.create!(label: "Bench")
      name = MetaField.create!(meta_table: table, label: "Name", field_type: "text")
      amount = MetaField.create!(meta_table: table, label: "Amount", field_type: "decimal")
      kind = MetaField.create!(meta_table: table, label: "Kind", field_type: "choice", choices: %w[A B C D])
      day = MetaField.create!(meta_table: table, label: "Day", field_type: "date")
      table.reload
      now = Time.current
      first_day = Date.current.beginning_of_year
      (1..n).each_slice(1000) do |keys|
        MetaRecord.insert_all!(keys.map { |k| {meta_table_id: table.id, key: k, created_at: now, updated_at: now} })
        ids = MetaRecord.where(meta_table_id: table.id, key: keys).pluck(:key, :id)
        MetaValue.insert_all!(
          ids.flat_map { |k, id|
            [
              {meta_record_id: id, meta_field_id: name.id, value: "Item #{k}"},
              {meta_record_id: id, meta_field_id: amount.id, value: (k % 1000).to_s},
              {meta_record_id: id, meta_field_id: kind.id, value: %w[A B C D][k % 4]},
              {meta_record_id: id, meta_field_id: day.id, value: (first_day + (k % 365)).iso8601}
            ]
          }
        )
      end

      table.bump_key!(n + 1)
      filters = [{"field_id" => kind.id, "op" => "eq", "value" => "B"}]
      above = [{"field_id" => amount.id, "op" => "gt", "value" => "500"}]
      sort = {"field_id" => amount.id, "dir" => "desc"}
      cases = {
        "list page 1, filter + numeric sort" => -> (s) { s.list(table, page: 1, per: 20, filters: filters, sort: sort) },
        "list page 1, filter + text sort" => -> (s) {
          s.list(table, page: 1, per: 20, filters: filters, sort: {"field_id" => name.id, "dir" => "asc"})
        },
        "list page 50" => -> (s) { s.list(table, page: 50, per: 20) },
        "search" => -> (s) { s.list(table, search: "Item 42") },
        "count with filter" => -> (s) { s.count(table, filters: filters) },
        "count above amount" => -> (s) { s.count(table, filters: above) },
        "sum of amount" => -> (s) { s.aggregate(table, "sum", amount) },
        "chart by kind" => -> (s) { s.series(table, kind, "sum", amount) },
        "chart by month" => -> (s) { s.series(table, day, "count", nil, bucket: "month") },
        "find one" => -> (s) { s.find(table, n / 2) },
        "create one" => -> (s) { s.create(table, "name" => "New", "amount" => "1", "kind" => "A") }
      }
      measure = -> (store) { cases.transform_values { |c| timed.call(3) { c.call(store) } } }
      eav = measure.call(Store::Eav.new)
      apply_ms = timed.call { Materializer::Apply.new.call }
      sql = measure.call(Store::Sql.new)
      revert_ms = timed.call { Materializer::Revert.new.call }
      puts("#{n} records, #{ActiveRecord::Base.connection.adapter_name}")
      puts(format("%-36s %12s %12s %8s", "operation", "flexible ms", "real tables", "speedup"))
      cases.each_key { |k| puts(format("%-36s %12.1f %12.1f %7.1fx", k, eav[k], sql[k], eav[k] / [sql[k], 0.1].max)) }
      puts("apply #{apply_ms.round} ms, return #{revert_ms.round} ms (both verified)")
      raise ActiveRecord::Rollback
    end
  end
end
