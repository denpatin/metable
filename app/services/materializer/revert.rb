module Materializer
  class Revert
    include Progress

    BATCH = 500

    def initialize(backup: false)
      @backup = backup
    end

    def call
      DataMode.switch(from: DataMode::MATERIALIZED, to: DataMode::METABLE) do
        Backup.write! if @backup
        ActiveRecord::Base.with_connection { |c| dismantle(c) }
      end
    end

    private

    def dismantle(c)
      tables = MetaTable.includes(:fields).to_a
      sql = Store::Sql.new
      track(tables.sum { |table| sql.count(table) } * 3)
      rows = tables.sum { |table| copy_rows(table, sql) }
      SchemaSync.refresh_statistics(c, [MetaRecord.table_name, MetaValue.table_name])
      Verify.new(sql, Store::Eav.new).call(tables) { |count| advance(count) }
      drop_tables(c, tables)
      c.schema_cache.clear!
      Activity.log_switch!("revert", tables: tables.size, rows: rows)
    end

    def drop_tables(c, tables)
      tables.each do |table|
        table.reference_fields.each { |field| SchemaSync.remove_constraints(c, table.sql_name, field.column_name) }
      end

      c.drop_table(*tables.map(&:sql_name), if_exists: true) if tables.any?
    end

    def copy_rows(table, sql)
      copied = 0
      sql.each_batch(table, of: BATCH) do |rows|
        insert_records(table, rows)
        insert_values(table, rows)
        copied += rows.size
        advance(rows.size)
      end

      table.bump_key!(sql.next_key(table))
      copied
    end

    def insert_records(table, rows)
      MetaRecord.insert_all!(
        rows.map do |row|
          {meta_table_id: table.id, key: row.key, created_at: row.created_at, updated_at: row.updated_at}
        end
      )
    end

    def insert_values(table, rows)
      ids = MetaRecord.where(meta_table_id: table.id, key: rows.map(&:key)).pluck(:key, :id).to_h
      values = rows.flat_map do |row|
        table.stored_fields.filter_map do |field|
          value = row.values[field.name]
          MetaValue.row(ids[row.key], field, value) unless value.nil?
        end
      end

      MetaValue.insert_all!(values) if values.any?
    end
  end
end
