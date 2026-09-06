module DashboardsHelper
  def period_params
    return {} unless @period
    return {period: "custom", from: @period.from.iso8601, to: @period.to.iso8601} if @period.custom?
    {period: @period.key}
  end

  def summary_value(widget, value)
    return "—" if value.nil?
    field = widget.aggregate_field
    return FieldType.display("money", value, currency: field.currency) if field&.money? && widget.aggregate != "count"
    format_number(value)
  end

  def compare_line(widget, value, previous)
    now = value.to_f
    was = previous.to_f
    change = now - was
    sign = change.positive? ? "+" : "−"
    text = if change.zero?
      "0"
    elsif was.zero?
      "#{sign}#{summary_value(widget, change.abs)}"
    else
      "#{sign}#{(change.abs / was * 100).round}%"
    end

    arrow = change.positive? ? "▲" : change.negative? ? "▼" : "•"
    color = change.positive? ? "text-emerald-700" : change.negative? ? "text-red-600" : "text-zinc-500"
    safe_join(
      [
        tag.span("#{arrow} #{text}", class: "font-medium #{color}"),
        " ",
        tag.span(t("widgets.vs_previous", was: summary_value(widget, previous)), class: "text-zinc-500")
      ]
    )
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
      filters.empty? ? nil : app_widget_records_path(@page, widget, period_params.merge(drill: filters))
    end
  end

  def drill_link(text, url) = url ? link_to(text, url, class: "hover:underline", data: {turbo_frame: "_top"}) : text

  def drill_label(table, filter)
    field = filter["field_id"].to_s == Store::ADDED.id ? Store::ADDED : table.fields.find { |f|
      f.id == filter["field_id"].to_i
    }
    return nil if field.nil?
    value = case filter["op"]
    when "empty"
      t("widgets.empty_group")
    when "within"
      Period.parse(filter["value"])&.label
    else
      field.is_a?(Store::Added) ? filter["value"] : display_value(
        field,
        FieldType.cast(field.field_type, filter["value"])
      )
    end

    "#{field.label}: #{value}"
  rescue FieldType::CastError
    nil
  end
end
