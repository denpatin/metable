module WidgetsHelper
  def widget_query(widget) = WidgetQuery.new(widget, store: store, period: @period)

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
    fields = widget.fields.map(&:label).join(" · ")
    case widget.kind
    when "table"
      [
        fields,
        t("builder.summary.per_page", count: widget.per_page),
        (t("builder.summary.filters", count: widget.filters.size) if widget.filters.any?)
      ].compact.join(" · ")
    when "pivot"
      [widget.row_field&.label, widget.col_field&.label, Widget.aggregate_label(widget.aggregate)].compact.join(" · ")
    when "latest", "people", "timeline"
      [widget.meta_table&.label || t("widgets.all_things"), t("widgets.actions.#{widget.journal_action || "all"}")].join(
        " · "
      )
    when "form"
      fields
    when "stat"
      [Widget.aggregate_label(widget.aggregate), widget.aggregate_field&.label].compact.join(" · ")
    when "chart"
      [
        Widget.chart_label(widget.chart_type),
        Widget.aggregate_label(widget.aggregate),
        widget.aggregate_field&.label,
        widget.group_field&.label
      ].compact.join(" · ")
    when "text"
      truncate(widget.setting("body").to_s, length: 140)
    when "live"
      [truncate(widget.setting("url").to_s, length: 60), widget.setting("path")].compact.join(" · ")
    when "image"
      widget.image.attached? ? widget.image.filename.to_s : truncate(widget.setting("url").to_s, length: 80)
    when "link"
      widget.link_page ? "→ #{widget.link_page.title}" : truncate(widget.setting("href").to_s, length: 60)
    end
  end
end
