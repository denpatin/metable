module SchemaSync
  extend self

  def table_created(table)
    ddl { |c| c.create_table(table.sql_name) { |t| t.timestamps } }
  end

  def table_renamed(old_name, new_name)
    ddl { |c| c.rename_table("mt_#{old_name}", "mt_#{new_name}") }
  end

  def table_dropped(table)
    ddl { |c| c.drop_table(table.sql_name, if_exists: true) }
  end

  def field_added(field)
    return unless field.stored?
    ddl do |c|
      add_column(c, field)
      add_constraints(c, field) if field.reference?
    end
  end

  def field_removed(field)
    return unless field.stored?
    ddl do |c|
      table = field.meta_table.sql_name
      remove_constraints(c, field) if field.reference?
      c.remove_column(table, field.column_name) if c.column_exists?(table, field.column_name)
    end
  end

  def field_changed(field, old_name:, old_type:)
    old_stored = old_type != "computed"
    return unless old_stored || field.stored?
    ddl do |c|
      table = field.meta_table.sql_name
      old_column = old_type == "reference" ? "#{old_name}_id" : old_name
      type_changed = old_type != field.field_type
      if !old_stored
        add_column(c, field)
        add_constraints(c, field) if field.reference?
      elsif !field.stored?
        if old_type == "reference" && c.foreign_key_exists?(table, column: old_column)
          c.remove_foreign_key(table, column: old_column)
        end

        c.remove_column(table, old_column)
      elsif type_changed && (old_type == "reference" || field.reference?)
        if old_type == "reference" && c.foreign_key_exists?(table, column: old_column)
          c.remove_foreign_key(table, column: old_column)
        end

        c.remove_column(table, old_column)
        add_column(c, field)
        add_constraints(c, field) if field.reference?
      else
        c.rename_column(table, old_column, field.column_name) if old_column != field.column_name
        if type_changed
          type, options = FieldType.column(field.field_type)
          c.change_column(table, field.column_name, type, **options)
        end
      end
    end
  end

  def add_column(c, field)
    type, options = FieldType.column(field.field_type)
    c.add_column(field.meta_table.sql_name, field.column_name, type, **options)
  end

  def add_constraints(c, field)
    table = field.meta_table.sql_name
    column = field.column_name
    c.add_index(table, column) unless c.index_exists?(table, column)
    unless c.foreign_key_exists?(table, column: column)
      c.add_foreign_key(table, field.target_table.sql_name, column: column, on_delete: :nullify)
    end
  end

  def remove_constraints(c, field)
    table = field.meta_table.sql_name
    column = field.column_name
    c.remove_foreign_key(table, column: column) if c.foreign_key_exists?(table, column: column)
    c.remove_index(table, column) if c.index_exists?(table, column)
  end

  def version = Setting.get("schema_version")

  def bump!
    Setting.set("schema_version", SecureRandom.hex(8))
    Store.reset!
  end

  private

  def ddl
    return unless DataMode.materialized?
    ActiveRecord::Base.with_connection do |c|
      yield c
      c.schema_cache.clear!
      c.clear_cache!
    end

    bump!
  end
end
