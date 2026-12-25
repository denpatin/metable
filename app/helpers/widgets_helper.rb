module WidgetsHelper
  def widget_picture(widget)
    return widget.setting("url").presence unless widget.image.attached?

    rails_representation_path(widget.image.variant(resize_to_limit: Uploads::PICTURE))
  end

  def widget_style(widget)
    left = widget.x * 100.0 / Widget::COLUMNS
    width = widget.w * 100.0 / Widget::COLUMNS
    "left:#{left}%;width:#{width}%;top:#{widget.y * Widget::ROW_HEIGHT}px;height:#{widget.h * Widget::ROW_HEIGHT}px"
  end

  def page_height(widgets)
    rows = widgets.map { |w| w.y + w.h }.max || 8
    "#{[rows, 8].max * Widget::ROW_HEIGHT}px"
  end

  def widget_summary(widget)
    parts = case widget.kind
    when "table"
      table_summary(widget)
    when "form"
      widget.fields.map(&:label)
    when "stat", "chart", "pivot"
      figure_summary(widget)
    when *Widget::JOURNAL
      actions = t("widgets.actions.#{widget.journal_action || "all"}")
      [widget.meta_table&.label || t("widgets.all_things"), actions]
    else
      content_summary(widget)
    end

    safe_join(Array(parts).compact, " · ")
  end

  private

  def table_summary(widget)
    filters = t("builder.summary.filters", count: widget.filters.size) if widget.filters.any?
    [*widget.fields.map(&:label), t("builder.summary.per_page", count: widget.per_page), filters]
  end

  def figure_summary(widget)
    aggregate = Widget.aggregate_label(widget.aggregate)
    case widget.kind
    when "stat"
      [aggregate, widget.aggregate_field&.label]
    when "pivot"
      [widget.row_field&.label, widget.col_field&.label, aggregate]
    else
      [Widget.chart_label(widget.chart_type), aggregate, widget.aggregate_field&.label, widget.group_field&.label]
    end
  end

  def excerpt(widget, name, length) = truncate(widget.setting(name).to_s, length: length, escape: false)

  def content_summary(widget)
    case widget.kind
    when "text"
      excerpt(widget, "body", 140)
    when "live"
      [excerpt(widget, "url", 60), widget.setting("path")]
    when "image"
      widget.image.attached? ? widget.image.filename.to_s : excerpt(widget, "url", 80)
    when "link"
      page = widget.link_page
      page ? "→ #{page.title}" : excerpt(widget, "href", 60)
    end
  end
end
