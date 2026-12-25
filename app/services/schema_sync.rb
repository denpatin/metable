module SchemaSync
  extend self

  def table_created(table)
    ddl { |c| c.create_table(table.sql_name, &:timestamps) }
  end

  def table_renamed(old_name, new_name)
    ddl { |c| c.rename_table("mt_#{old_name}", "mt_#{new_name}") }
  end

  def table_dropped(table)
    ddl { |c| c.drop_table(table.sql_name, if_exists: true) }
  end

  def field_added(field)
    ddl { |c| add_field(c, field) } if field.stored?
  end

  def field_removed(field)
    ddl { |c| remove_column(c, field.meta_table.sql_name, field.column_name) } if field.stored?
  end

  def field_changed(field, old_name:, old_type:)
    was_stored = old_type != "computed"
    return unless was_stored || field.stored?

    ddl do |c|
      table = field.meta_table.sql_name
      old_column = old_type == "reference" ? "#{old_name}_id" : old_name
      retyped = old_type != field.field_type
      if retyped && [old_type, field.field_type].intersect?(%w[reference computed])
        remove_column(c, table, old_column) if was_stored
        add_field(c, field) if field.stored?
      else
        c.rename_column(table, old_column, field.column_name) if old_column != field.column_name
        if retyped
          type, options = FieldType.column(field.field_type)
          c.change_column(table, field.column_name, type, **options)
        end
      end
    end
  end

  def add_constraints(c, field)
    table = field.meta_table.sql_name
    column = field.column_name
    c.add_index(table, column) unless c.index_exists?(table, column)
    return if c.foreign_key_exists?(table, column: column)

    c.add_foreign_key(table, field.target_table.sql_name, column: column, on_delete: :nullify)
  end

  def remove_constraints(c, table, column)
    c.remove_foreign_key(table, column: column) if c.foreign_key_exists?(table, column: column)
    c.remove_index(table, column) if c.index_exists?(table, column)
  end

  def refresh_statistics(c, names)
    names.each { |name| c.execute("ANALYZE #{c.quote_table_name(name)}") }
  end

  def version = DataState.current.version

  def bump!
    DataState.current.update!(version: SecureRandom.hex(8))
    Store.reset!
  end

  private

  def add_field(c, field)
    type, options = FieldType.column(field.field_type)
    c.add_column(field.meta_table.sql_name, field.column_name, type, **options)
    add_constraints(c, field) if field.reference?
  end

  def remove_column(c, table, column)
    return unless c.column_exists?(table, column)

    remove_constraints(c, table, column)
    c.remove_column(table, column)
  end

  def ddl
    DataMode.hold do |mode|
      next if mode != DataMode::MATERIALIZED

      ActiveRecord::Base.with_connection do |c|
        yield c
        c.schema_cache.clear!
        c.clear_cache!
      end

      bump!
    end
  end
end
