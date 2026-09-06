module Backup
  extend self

  DIR = Rails.root.join(Rails.env.test? ? "tmp/backups" : "storage/backups")

  def build(store = Store.current)
    {
      "version" => 1,
      "mode" => DataMode.current,
      "exported_at" => Time.current.iso8601,
      "entities" => MetaTable.includes(fields: :relation).order(:id).map { |table| entity(table, store) }
    }
  end

  def write!(store = Store.current, files: false)
    FileUtils.mkdir_p(DIR)
    stamp = Time.current.strftime("%Y%m%d-%H%M%S-%L")
    path = DIR.join("#{stamp}-#{DataMode.current}.json")
    File.write(path, JSON.generate(build(store)))
    copy_files(DIR.join("#{stamp}-files")) if files
    path
  end

  private

  def entity(table, store)
    rows = []
    store.each_row(table) do |row|
      values = table
        .stored_fields
        .filter_map { |f| v = row.values[f.name] and [f.name, FieldType.serialize(f.field_type, v)] }
        .to_h
      rows <<
        {
          "key" => row.key,
          "created_at" => row.created_at&.iso8601(6),
          "updated_at" => row.updated_at&.iso8601(6),
          "values" => values
        }
    end

    {
      "name" => table.name,
      "label" => table.label,
      "next_key" => table.next_key,
      "fields" => table.fields.map { |f|
        {
          "name" => f.name,
          "label" => f.label,
          "type" => f.field_type,
          "required" => f.required,
          "options" => f.options,
          "target" => f.relation&.target_table&.name
        }
      },
      "rows" => rows,
      "files" => table.files_blobs.map { |blob|
        {
          "id" => blob.id,
          "key" => blob.key,
          "name" => blob.filename.to_s,
          "type" => blob.content_type,
          "size" => blob.byte_size,
          "checksum" => blob.checksum
        }
      }
    }
  end

  def copy_files(dir)
    FileUtils.mkdir_p(dir)
    ActiveStorage::Blob.find_each { |blob| blob.open { |file| FileUtils.cp(file.path, dir.join(blob.key)) } }
  end
end
