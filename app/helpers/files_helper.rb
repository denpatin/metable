module FilesHelper
  def file_entries(value)
    FieldType.cast("files", value) || []
  rescue FieldType::CastError
    []
  end

  def file_blob(entry)
    ActiveStorage::Blob.instantiate(
      "id" => entry["id"],
      "filename" => entry["name"],
      "content_type" => entry["type"],
      "byte_size" => entry["size"],
      "key" => nil,
      "service_name" => nil,
      "metadata" => nil
    )
  end

  def file_image?(entry) = ActiveStorage.variable_content_types.include?(entry["type"])

  def file_url(entry) = rails_blob_path(file_blob(entry))

  def file_thumb_url(entry) = rails_representation_path(file_blob(entry).variant(resize_to_fill: Uploads::THUMB))

  def file_ext(entry) = File.extname(entry["name"]).delete(".").upcase.first(5).presence || "FILE"

  def file_icon(entry, size: 10)
    if file_image?(entry)
      image_tag(file_thumb_url(entry), alt: "", class: "h-#{size} w-#{size} shrink-0 rounded object-cover")
    else
      tag.span(file_ext(entry), class: "file-ext h-#{size} w-#{size}")
    end
  end

  def files_preview(value, limit: 3)
    entries = file_entries(value)
    icons = entries.first(limit).map do |entry|
      link_to(file_icon(entry, size: 9), file_url(entry), target: "_blank", rel: "noopener", title: entry["name"])
    end

    icons << tag.span(t("uploads.more", count: entries.size - limit), class: "muted") if entries.size > limit
    tag.span(safe_join(icons), class: "inline-flex items-center gap-1.5")
  end
end
