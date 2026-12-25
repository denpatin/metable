module Backup
  extend self

  def dir = Rails.configuration.x.backups.join(Tenant.current.schema)

  def write!(store = Store.current, files: false)
    FileUtils.mkdir_p(dir)
    stamp = Time.current.strftime("%Y%m%d-%H%M%S-%L")
    path = dir.join("#{stamp}-#{DataMode.current}.json")
    path.open("w") { |io| dump(io, store) }
    copy_files(dir.join("#{stamp}-files")) if files
    path
  end

  def dump(io, store = Store.current)
    head = {"version" => 1, "mode" => DataMode.current, "exported_at" => Time.current.iso8601}
    tables = MetaTable.includes({fields: {relation: :target_table}}, files_attachments: :blob).order(:id)
    nest(io, head, "entities") do |entities|
      tables.each do |table|
        entities.add { nest(io, entity(table), "rows") { |rows| dump_rows(rows, table, store) } }
      end
    end
  end

  private

  Items = Struct.new(:io, :started) do
    def add
      io << ",\n" if started
      self.started = true
      yield
    end
  end

  def nest(io, attributes, name)
    io << attributes.to_json.delete_suffix("}") << ",#{name.to_json}:[\n"
    yield Items.new(io, false)
    io << "\n]}"
  end

  def dump_rows(rows, table, store)
    store.each_row(table) { |row| rows.add { rows.io << record(row, table).to_json } }
  end

  def record(row, table)
    {
      "key" => row.key,
      "created_at" => row.created_at.iso8601(6),
      "updated_at" => row.updated_at.iso8601(6),
      "values" => table
        .stored_fields
        .to_h { |field| [field.name, FieldType.serialize(field.field_type, row.values[field.name])] }
        .compact
    }
  end

  def entity(table)
    {
      "name" => table.name,
      "label" => table.label,
      "next_key" => table.next_key,
      "fields" => table.fields.map { |field| parameter(field) },
      "files" => table.files_blobs.map { |blob| file(blob) }
    }
  end

  def parameter(field)
    {
      "name" => field.name,
      "label" => field.label,
      "type" => field.field_type,
      "required" => field.required,
      "options" => field.options,
      "target" => field.target_table&.name
    }
  end

  def file(blob)
    {
      "id" => blob.id,
      "key" => blob.key,
      "name" => blob.filename.to_s,
      "type" => blob.content_type,
      "size" => blob.byte_size,
      "checksum" => blob.checksum
    }
  end

  def copy_files(dir)
    FileUtils.mkdir_p(dir)
    ActiveStorage::Blob.find_each { |blob| blob.open { |file| FileUtils.cp(file.path, dir.join(blob.key)) } }
  end
end
