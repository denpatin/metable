module Materializer
  class Apply
    include Progress

    BATCH = 500

    def initialize(force: false, backup: false)
      @force = force
      @backup = backup
    end

    def call
      DataMode.switch(from: DataMode::METABLE, to: DataMode::MATERIALIZED) do
        report = Preflight.new.run
        raise Blocked, report if report.blocking? && !@force

        Backup.write! if @backup
        ActiveRecord::Base.with_connection { |c| build(c, report.nulls) }
        report
      end
    end

    private

    def build(c, nulls)
      tables = MetaTable.includes(:fields).to_a
      create_tables(c, tables)
      sql = Store::Sql.new
      eav = Store::Eav.new
      track(MetaRecord.count * 3)
      rows = tables.sum { |table| copy_rows(table, eav, sql, nulls) }
      tables.each { |table| sql.raise_next_key(table, table.next_key) }
      SchemaSync.refresh_statistics(c, tables.map(&:sql_name))
      Verify.new(eav, sql, nulls: nulls).call(tables) { |count| advance(count) }
      tables.each { |table| table.reference_fields.each { |field| SchemaSync.add_constraints(c, field) } }
      clear_flexible
      Activity.log_switch!("apply", tables: tables.size, rows: rows)
    end

    def clear_flexible = [MetaValue, MetaRecord].each(&:delete_all)

    def create_tables(c, tables)
      tables.each { |table| create_table(c, table) }
      c.schema_cache.clear!
    end

    def create_table(c, table)
      c.create_table(table.sql_name) do |t|
        table.stored_fields.each do |field|
          type, options = FieldType.column(field.field_type)
          t.column(field.column_name, type, **options)
        end

        t.timestamps
      end
    end

    def copy_rows(table, eav, sql, nulls)
      model = sql.model_for(table)
      fields = table.stored_fields
      copied = 0
      eav.each_batch(table, of: BATCH) do |rows|
        model.insert_all!(rows.map { |row| attributes(row, fields, nulls) })
        copied += rows.size
        advance(rows.size)
      end

      copied
    end

    def attributes(row, fields, nulls)
      attrs = {"id" => row.key, "created_at" => row.created_at, "updated_at" => row.updated_at}
      fields.each do |field|
        value = row.values[field.name]
        value = nil if nulls.include?([field.id, row.key])
        attrs[field.column_name] = FieldType.dump(field.field_type, value)
      end

      attrs
    end
  end
end
