module ChartHelper
  def chart_svg(type, data, aspect: 0.6, drill: nil)
    summary = data.is_a?(Store::Summary) ? data : Store::Summary.simple(data)
    return content_tag(:p, t("widgets.no_data"), class: "muted") if summary.rows.empty?

    height = (Chart::WIDTH * aspect.clamp(0.12, 1.2)).round
    content_tag(
      :svg,
      Chart.for(type).new(self, summary, height: height, drill: drill).call,
      viewBox: "0 0 #{Chart::WIDTH} #{height}",
      preserveAspectRatio: "xMidYMid meet",
      class: "h-full w-full",
      role: "img",
      "aria-label": chart_label(summary),
      "data-controller": "drill"
    )
  end

  def widget_aspect(widget)
    ((widget.h * Widget::ROW_HEIGHT) - 64.0) / (widget.w * 1400.0 / Widget::COLUMNS)
  end

  private

  def chart_label(summary)
    summary.rows.map { |row| "#{row.label}: #{chart_values(summary, row)}" }.join(", ")
  end

  def chart_values(summary, row)
    return format_number(summary.row_totals[row.key]) unless summary.split?

    summary.cols.map { |col| "#{col.label} #{format_number(summary.cells[[row.key, col.key]])}" }.join(", ")
  end
end
