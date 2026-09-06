module Materializer
  class Apply
    BATCH = 500

    def initialize(force: false, backup: false)
      @force = force
      @backup = backup
    end

    def call
      raise Error, "already materialized" if DataMode.materialized?
      report = Preflight.new.run
      raise Blocked.new(report) if report.blocking? && !@force
      nulls = report.nulls
      Backup.write! if @backup
      ActiveRecord::Base.transaction do
        ActiveRecord::Base.with_connection do |c|
          tables = MetaTable.includes(:fields).to_a
          tables.each { |table| create_table(c, table) }
          c.schema_cache.clear!
          sql = Store::Sql.new
          eav = Store::Eav.new
          rows = tables.sum { |table| copy_rows(table, eav, sql, nulls) }
          tables.each { |table| c.reset_pk_sequence!(table.sql_name) if c.respond_to?(:reset_pk_sequence!) }
          Verify.new(eav, sql, nulls: nulls).call(tables)
          tables.each { |table| table.reference_fields.each { |field| SchemaSync.add_constraints(c, field) } }
          MetaValue.delete_all
          MetaRecord.delete_all
          DataMode.set(DataMode::MATERIALIZED)
          SchemaSync.bump!
          Activity.log!(
            "apply",
            "database",
            label: "#{I18n.t("storage.tables_count", count: tables.size)}, #{I18n.t("storage.rows", count: rows)}"
          )
        end
      end

      Store.reset!
      report
    end

    private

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
      end

      copied
    end

    def attributes(row, fields, nulls)
      attrs = {"id" => row.key, "created_at" => row.created_at, "updated_at" => row.updated_at}
      fields.each do |field|
        value = row.values[field.name]
        value = nil if nulls.include?([field.id, row.key])
        value = nil if value.is_a?(String) && !FieldType::TEXTUAL.include?(field.field_type)
        attrs[field.column_name] = FieldType.dump(field.field_type, value)
      end

      attrs
    end
  end
end
