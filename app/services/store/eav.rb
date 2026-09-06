module Store
  class Eav < Base
    SQL_SORTABLE = (FieldType::TEXTUAL + FieldType::DATED + %w[time boolean secret]).freeze

    def all(table)
      @rows ||= {}
      @rows[table.id] ||= rows_for(table, records(table).order(key: :desc))
    end

    def each_batch(table, of: 500)
      records(table).in_batches(of: of) { |relation| yield rows_for(table, relation.order(:id)) }
    end

    def list(table, page: 1, per: 20, filters: [], sort: nil, search: nil)
      scope, leftovers = scope_for(table, filters, search)
      page = [page.to_i, 1].max
      offset = (page - 1) * per
      sort_field = sort && table.fields.find { |f| f.id == sort["field_id"].to_i }
      if leftovers.empty? && (sort_field.nil? || SQL_SORTABLE.include?(sort_field.field_type))
        total = scope.count
        rows = rows_for(table, sorted(scope, sort_field, sort&.dig("dir")).offset(offset).limit(per))
      else
        rows = filter_rows(rows_for(table, scope.order(key: :desc)), leftovers)
        rows = sort_rows(rows, sort_field, sort["dir"]) if sort_field
        total = rows.size
        rows = rows[offset, per] || []
      end

      Page.new(rows: warm_rows(rows), total: total, page: page, per: per)
    end

    def find(table, key)
      record = records(table).find_by(key: key)
      return nil if record.nil?
      raw = MetaValue.where(meta_record_id: record.id).pluck(:meta_field_id, :value).to_h
      build_row(table, record.key, record.created_at, record.updated_at, raw, table.fields.to_a)
    end

    def count(table, filters: [])
      scope, leftovers = scope_for(table, filters, nil)
      return scope.count if leftovers.empty?
      filter_rows(rows_for(table, scope, leftover_fields(leftovers)), leftovers).size
    end

    def invalidate(table)
      @rows&.delete(table.id)
      super
    end

    def aggregate(table, op, field, filters: [])
      return count(table, filters: filters) if op == "count" || field.nil?
      scope, leftovers = scope_for(table, filters, nil)
      if leftovers.empty?
        raw = MetaValue.where(meta_field_id: field.id, meta_record_id: scope.select(:id)).pluck(:value)
        return reduce(op, raw.map { |value| read_value(field, value) })
      end

      rows = filter_rows(rows_for(table, scope, [field, *leftover_fields(leftovers)].uniq), leftovers)
      reduce(op, rows.map { |row| row.values[field.name] })
    end

    private

    def records(table) = MetaRecord.where(meta_table_id: table.id)

    def values_of(field)
      MetaValue
        .where(meta_field_id: field.id)
        .where(MetaValue.arel_table[:meta_record_id].eq(MetaRecord.arel_table[:id]))
    end

    def rows_for(table, scope, fields = nil)
      partial = !fields.nil?
      records = partial ? scope.pluck(:id, :key, :created_at) : scope.pluck(:id, :key, :created_at, :updated_at)
      return [] if records.empty?
      fields ||= table.fields.to_a
      raw = raw_values(scope, fields.select(&:stored?))
      records.map { |id, key, created_at, updated_at|
        build_row(table, key, created_at, updated_at, raw[id], fields, partial: partial)
      }
    end

    def rows_for_keys(table, keys) = rows_for(table, records(table).where(key: keys))

    def text_rows(table, fields) = rows_for(table, records(table), fields)

    def tuples(table, fields, filters)
      scope, leftovers = scope_for(table, filters, nil)
      stored = fields.reject { |f| f.is_a?(Added) }
      if leftovers.any?
        rows = filter_rows(rows_for(table, scope, (stored + leftover_fields(leftovers)).uniq), leftovers)
        return rows.map { |row| fields.map { |field| row.value_of(field) } }
      end

      records = fields.size == stored.size ? scope.pluck(:id).map { |id| [id, nil] } : scope.pluck(:id, :created_at)
      raw = raw_values(scope, stored)
      records.map { |id, created_at|
        values = raw[id]
        fields.map { |field| field.is_a?(Added) ? created_at : read_value(field, values[field.id]) }
      }
    end

    def raw_values(scope, fields)
      raw = Hash.new { |hash, id| hash[id] = {} }
      return raw if fields.empty?
      MetaValue
        .where(meta_record_id: scope.select(:id), meta_field_id: fields.map(&:id))
        .pluck(:meta_record_id, :meta_field_id, :value)
        .each { |record_id, field_id, value| raw[record_id][field_id] = value }
      raw
    end

    def leftover_fields(leftovers) = leftovers.filter_map { |field, _, _| field unless field.is_a?(Added) }

    def scope_for(table, filters, search)
      scope = records(table)
      leftovers = []
      resolve_filters(table, filters).each do |field, op, value|
        predicate = predicate(scope, field, op, value)
        predicate ? scope = predicate : leftovers << [field, op, value]
      end

      [search.present? ? searched(table, scope, search) : scope, leftovers]
    end

    def predicate(scope, field, op, value)
      return scope.where(key: value) if op == "mine"
      return predicate_on_added(scope, op, value) if field.is_a?(Added)
      case op
      when "within"
        scope.where(values_of(field).where(value: serialized_bounds(field, value)).arel.exists)
      when "eq"
        scope.where(values_of(field).where(value: FieldType.serialize(field.field_type, value)).arel.exists)
      when "ne"
        scope.where.not(values_of(field).where(value: FieldType.serialize(field.field_type, value)).arel.exists)
      when "contains"
        pattern = "%#{MetaValue.sanitize_sql_like(value.to_s)}%"
        scope.where(values_of(field).where(MetaValue.arel_table[:value].matches(pattern)).arel.exists)
      when "empty"
        scope.where.not(values_of(field).arel.exists)
      when "present"
        scope.where(values_of(field).arel.exists)
      end
    end

    def predicate_on_added(scope, op, value)
      column = MetaRecord.arel_table[:created_at]
      case op
      when "within"
        scope.where(created_at: value.times)
      when "eq"
        scope.where(created_at: value)
      when "ne"
        scope.where.not(created_at: value)
      when "gt"
        scope.where(column.gt(value))
      when "lt"
        scope.where(column.lt(value))
      when "empty"
        scope.none
      when "present"
        scope
      end
    end

    def serialized_bounds(field, period)
      if field.field_type == "date"
        period.from.iso8601..period.to.iso8601
      else
        period.times.begin.utc.iso8601..period.times.end.utc.iso8601
      end
    end

    def searched(table, scope, search)
      fields = textual_fields(table)
      return scope.none if fields.empty?
      pattern = "%#{MetaValue.sanitize_sql_like(search.to_s)}%"
      matches = MetaValue
        .where(meta_field_id: fields.map(&:id))
        .where(MetaValue.arel_table[:meta_record_id].eq(MetaRecord.arel_table[:id]))
        .where(MetaValue.arel_table[:value].matches(pattern))
      scope.where(matches.arel.exists)
    end

    def sorted(scope, field, direction)
      return scope.order(key: :desc) if field.nil?
      alias_name = "sort_values"
      join = <<~SQL
        LEFT JOIN meta_values #{alias_name}
        ON #{alias_name}.meta_record_id = meta_records.id AND #{alias_name}.meta_field_id = #{field.id.to_i}
      SQL
        .squish
      order = direction == "desc" ? "#{alias_name}.value DESC NULLS FIRST" : "#{alias_name}.value ASC NULLS LAST"
      scope.joins(join).order(Arel.sql(order)).order(key: :desc)
    end

    def insert(table, typed, key: nil)
      MetaRecord.transaction do
        key ? table.bump_key!(key + 1) : key = table.sequential_key!
        record = MetaRecord.create!(meta_table: table, key: key)
        write_values(record, table, typed)
      end

      invalidate(table)
      find(table, key)
    end

    def write(table, key, typed)
      record = records(table).find_by!(key: key)
      MetaRecord.transaction do
        write_values(record, table, typed)
        record.touch
      end

      invalidate(table)
      find(table, key)
    end

    def remove(table, key)
      record = records(table).find_by!(key: key)
      MetaRecord.transaction do
        referencing = MetaRelation.where(target_table_id: table.id).select(:meta_field_id)
        MetaValue.where(meta_field_id: referencing, value: key.to_s).delete_all
        record.destroy!
      end
    end

    def write_values(record, table, typed)
      existing = record.values.index_by(&:meta_field_id)
      fresh = []
      table.fields.each do |field|
        next unless typed.key?(field.name)
        value = typed[field.name]
        stored = existing[field.id]
        if value.nil?
          stored&.delete
        elsif stored
          stored.update!(value: FieldType.serialize(field.field_type, value))
        else
          fresh <<
            {meta_record_id: record.id, meta_field_id: field.id, value: FieldType.serialize(field.field_type, value)}
        end
      end

      MetaValue.insert_all!(fresh) if fresh.any?
    end

    def build_row(table, key, created_at, updated_at, raw, fields, partial: false)
      data = fields.to_h { |field| [field.name, read_value(field, raw[field.id])] }
      row = Row.new(table: table, key: key, values: data, created_at: created_at, updated_at: updated_at)
      partial ? row : finalize(row)
    end

    def read_value(field, raw)
      FieldType.cast(field.field_type, raw)
    rescue FieldType::CastError
      raw
    end

    def filter_rows(rows, leftovers)
      leftovers.reduce(rows) do |scope, (field, op, value)|
        scope.select { |row| matches?(row.value_of(field), op, value) }
      end
    end

    def matches?(actual, op, expected)
      case op
      when "eq"
        actual == expected
      when "ne"
        actual != expected
      when "contains"
        actual.to_s.downcase.include?(expected.to_s.downcase)
      when "gt"
        !actual.nil? && compare(actual, expected).positive?
      when "lt"
        !actual.nil? && compare(actual, expected).negative?
      when "empty"
        blank_value?(actual)
      when "present"
        !blank_value?(actual)
      when "within"
        expected.cover?(actual)
      else
        true
      end
    end

    def sort_rows(rows, field, direction)
      sorted = rows.sort { |a, b| compare(a.values[field.name], b.values[field.name]) }
      direction == "desc" ? sorted.reverse : sorted
    end
  end
end
