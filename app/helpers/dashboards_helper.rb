module DashboardsHelper
  TRENDS = {
    1 => {arrow: "▲", sign: "+", color: "text-emerald-700"},
    0 => {arrow: "•", sign: "", color: "text-zinc-500"},
    -1 => {arrow: "▼", sign: "−", color: "text-red-600"}
  }.freeze

  def summary_value(widget, value)
    return "—" if value.nil?

    field = widget.aggregate_field
    return FieldType.display("money", value, currency: field.currency) if field&.money? && widget.aggregate != "count"

    format_number(value)
  end

  def compare_line(widget, value, previous)
    trend = TRENDS.fetch(value.to_f <=> previous.to_f)
    change = tag.span(
      "#{trend[:arrow]} #{trend[:sign]}#{change_text(widget, value.to_f, previous.to_f)}",
      class: "font-medium #{trend[:color]}"
    )
    note = tag.span(t("widgets.vs_previous", was: summary_value(widget, previous)), class: "text-zinc-500")
    safe_join([change, note], " ")
  end

  def drill_filter(field, key, bucket)
    return nil if key == Store::OTHER
    return {"field_id" => field.id, "op" => "empty"} if key.nil?
    return {"field_id" => field.id, "op" => "within", "value" => bucket_key(key, bucket)} if field.dated?

    {"field_id" => field.id, "op" => "eq", "value" => key.is_a?(BigDecimal) ? key.to_s("F") : key.to_s}
  end

  def bucket_key(date, bucket)
    case bucket
    when "day"
      date.iso8601
    when "year"
      date.year.to_s
    else
      date.strftime("%Y-%m")
    end
  end

  def drill_for(widget, row_field, col_field = nil)
    lambda do |row, col = :none|
      filters = [
        drill_filter(row_field, row, widget.bucket),
        (drill_filter(col_field, col, widget.bucket) if col_field && col != :none)
      ].compact
      filters.empty? ? nil : app_widget_records_path(widget.page, widget, period_params.merge(drill: filters))
    end
  end

  def drill_link(text, url) = url ? link_to(text, url, class: "hover:underline", data: {turbo_frame: "_top"}) : text

  def drill_label(table, filter)
    id = filter["field_id"].to_s
    field = id == Store::ADDED.id ? Store::ADDED : table.fields.find { |known| known.id == id.to_i }
    "#{field.label}: #{drill_value(field, filter["op"], filter["value"])}" if field
  rescue FieldType::CastError
    nil
  end

  private

  def change_text(widget, now, was)
    return "0" if now == was
    return summary_value(widget, (now - was).abs) if was.zero?

    "#{((now - was).abs / was * 100).round}%"
  end

  def drill_value(field, operator, value)
    case operator
    when "empty"
      t("widgets.empty_group")
    when "within"
      Period.parse(value)&.label
    else
      field.is_a?(Store::Added) ? value : display_value(field, FieldType.cast(field.field_type, value))
    end
  end
end
