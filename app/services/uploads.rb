module Uploads
  extend self

  class Rejected < StandardError
  end

  KINDS = %w[images documents any].freeze
  DEFAULT_KIND = "documents"
  IMAGE_TYPES = %w[image/png image/jpeg image/gif image/webp].freeze
  DOCUMENT_TYPES = %w[
    application/pdf
    text/plain
    text/csv
    text/markdown
    application/rtf
    application/msword
    application/vnd.openxmlformats-officedocument.wordprocessingml.document
    application/vnd.ms-excel
    application/vnd.openxmlformats-officedocument.spreadsheetml.sheet
    application/vnd.ms-powerpoint
    application/vnd.openxmlformats-officedocument.presentationml.presentation
    application/vnd.oasis.opendocument.text
    application/vnd.oasis.opendocument.spreadsheet
    application/vnd.oasis.opendocument.presentation
    image/svg+xml
    image/heic
    application/zip
    application/x-7z-compressed
    application/vnd.rar
    application/gzip
  ]
    .freeze
  DEFAULT_LIMIT = 25
  MAX_LIMIT = 500
  GRACE = 1.hour
  THUMB = [96, 96].freeze
  PICTURE = [1920, 1920].freeze
  OWNERS = %w[MetaTable Widget].freeze

  def kind_label(kind) = I18n.t("uploads.kinds.#{kind}")

  def kind_options = KINDS.map { |kind| [kind_label(kind), kind] }

  def types(kind = Site.upload_kinds)
    case kind
    when "images"
      IMAGE_TYPES
    when "documents"
      IMAGE_TYPES + DOCUMENT_TYPES
    end
  end

  def accept = types&.join(",")

  def limit = Site.upload_limit.megabytes

  def store(upload, field:)
    type = check!(upload, types: types)
    blob = ActiveStorage::Blob.create_and_upload!(
      io: upload.tempfile,
      filename: upload.original_filename,
      content_type: type,
      identify: false
    )
    field.meta_table.files_attachments.create!(blob: blob)
    entry(blob)
  end

  def check!(upload, types:)
    raise Rejected, I18n.t("uploads.errors.missing") unless upload.respond_to?(:tempfile)
    io = upload.tempfile
    data_type = Marcel::MimeType.for(io)
    type = Marcel::MimeType.for(io, name: upload.original_filename.to_s)
    io.rewind
    raise Rejected, I18n.t("uploads.errors.type") if types && !types.include?(type)
    raise Rejected, I18n.t("uploads.errors.type") if IMAGE_TYPES.include?(type) && data_type != type
    raise Rejected, I18n.t("uploads.errors.size", mb: Site.upload_limit) if upload.size > limit
    type
  end

  def entry(blob)
    {"id" => blob.id, "name" => blob.filename.to_s, "type" => blob.content_type.to_s, "size" => blob.byte_size}
  end

  def entries(ids)
    ids = ids.map { |v| v.is_a?(Hash) ? v["id"] : v }.map(&:to_i).select(&:positive?).uniq
    return [] if ids.empty?
    blobs = ActiveStorage::Blob.where(id: ids).index_by(&:id)
    ids.filter_map { |id| blobs[id] && entry(blobs[id]) }
  end

  def stats
    scope = ActiveStorage::Blob.joins(:attachments).where(active_storage_attachments: {record_type: OWNERS})
    [scope.count, scope.sum(:byte_size)]
  end

  def sweep(before: GRACE.ago)
    referenced = referenced_ids
    removed = 0
    ActiveStorage::Attachment
      .where(record_type: "MetaTable", name: "files", created_at: ..before)
      .find_each do |attachment|
        next if referenced.include?(attachment.blob_id)
        attachment.purge
        removed += 1
      end

    ActiveStorage::Blob.unattached.where(created_at: ..before).find_each do |blob|
      blob.purge
      removed += 1
    end

    removed
  end

  private

  def referenced_ids
    store = Store.current
    ids = Set.new
    MetaTable.includes(:fields).find_each do |table|
      fields = table.fields.select(&:files?)
      next if fields.empty?
      store.each_row(table) do |row|
        fields.each { |field| Array(row.values[field.name]).each { |e| ids << e["id"] if e.is_a?(Hash) } }
      end
    end

    ids
  end
end
