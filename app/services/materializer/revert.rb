module Materializer
  class Revert
    BATCH = 500

    def initialize(backup: false)
      @backup = backup
    end

    def call
      raise Error, "not materialized" unless DataMode.materialized?
      Backup.write! if @backup
      ActiveRecord::Base.transaction do
        ActiveRecord::Base.with_connection do |c|
          tables = MetaTable.includes(:fields).to_a
          sql = Store::Sql.new
          rows = tables.sum { |table| copy_rows(table, sql) }
          Verify.new(sql, Store::Eav.new).call(tables)
          tables.each { |table| table.reference_fields.each { |field| SchemaSync.remove_constraints(c, field) } }
          tables.each { |table| c.drop_table(table.sql_name, if_exists: true) }
          c.schema_cache.clear!
          DataMode.set(DataMode::METABLE)
          SchemaSync.bump!
          Activity.log!(
            "revert",
            "database",
            label: "#{I18n.t("storage.tables_count", count: tables.size)}, #{I18n.t("storage.rows", count: rows)}"
          )
        end
      end

      Store.reset!
      true
    end

    private

    def copy_rows(table, sql)
      fields = table.stored_fields
      max = 0
      copied = 0
      sql.each_batch(table, of: BATCH) do |rows|
        now = Time.current
        MetaRecord.insert_all!(
          rows.map { |row|
            {
              meta_table_id: table.id,
              key: row.key,
              created_at: row.created_at || now,
              updated_at: row.updated_at || now
            }
          }
        )
        ids = MetaRecord.where(meta_table_id: table.id, key: rows.map(&:key)).pluck(:key, :id).to_h
        values = rows.flat_map do |row|
          fields.filter_map do |field|
            value = row.values[field.name]
            next if value.nil?
            {meta_record_id: ids[row.key], meta_field_id: field.id, value: FieldType.serialize(field.field_type, value)}
          end
        end

        MetaValue.insert_all!(values) if values.any?
        max = [max, rows.map(&:key).max].max
        copied += rows.size
      end

      table.bump_key!(max + 1)
      copied
    end
  end
end
