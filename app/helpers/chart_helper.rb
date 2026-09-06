module ChartHelper
  PALETTE = %w[#2563eb #0ea5e9 #10b981 #f59e0b #ef4444 #8b5cf6 #14b8a6 #f97316 #64748b #ec4899 #84cc16 #06b6d4].freeze
  WIDTH = 400

  def chart_svg(type, data, aspect: 0.6, drill: nil)
    summary = data.is_a?(Store::Summary) ? data : Store::Summary.simple(data)
    return content_tag(:p, t("widgets.no_data"), class: "muted") if summary.rows.empty?
    height = (WIDTH * aspect.clamp(0.12, 1.2)).round
    body = case type
    when "line"
      line_chart(summary, height, drill)
    when "pie"
      pie_chart(summary, height, drill)
    else
      bar_chart(summary, height, drill)
    end

    content_tag(
      :svg,
      body,
      viewBox: "0 0 #{WIDTH} #{height}",
      preserveAspectRatio: "xMidYMid meet",
      class: "h-full w-full",
      role: "img",
      "aria-label": chart_label(summary),
      "data-controller": "drill"
    )
  end

  def widget_aspect(widget)
    (widget.h * Widget::ROW_HEIGHT - 64.0) / (widget.w * 1400.0 / Widget::COLUMNS)
  end

  private

  def chart_label(summary)
    summary
      .rows
      .map { |row|
        if summary.split?
          cells = summary.cols.map { |col| "#{col.label} #{format_number(summary.cells[[row.key, col.key]])}" }
          "#{row.label}: #{cells.join(", ")}"
        else
          "#{row.label}: #{format_number(summary.row_totals[row.key])}"
        end
      }
      .join(", ")
  end

  def svg_link(content, url)
    return content unless url
    tag.g(
      content,
      class: "drill",
      role: "link",
      tabindex: 0,
      "data-url": url,
      "data-action": "click->drill#go keydown.enter->drill#go"
    )
  end

  def target(drill, row, col)
    return nil if drill.nil? || row.key == Store::OTHER || col&.key == Store::OTHER
    drill.call(row.key, col ? col.key : :none)
  end

  def axis_label(text, count)
    limit = [((WIDTH - 20.0) * label_step(count) / count / 6.2).floor, 4].max
    text = text.to_s
    text = text.sub(/[\s.\/-]\d{4}\z/, "") if text.length > limit
    truncate(text, length: limit, omission: "…")
  end

  def label_step(count) = (count / 12.0).ceil

  def labeled?(index, count) = (index % label_step(count)).zero?

  def axis_text(label, x, y, count)
    tag.text(axis_label(label, count), x: x, y: y, "text-anchor": "middle", "font-size": 10, fill: "#71717a")
  end

  def legend(summary, y = 12)
    step = (WIDTH - 20).to_f / summary.cols.size
    items = summary.cols.each_with_index.map do |col, j|
      x = 10 + step * j
      safe_join(
        [
          tag.rect(x: x.round(1), y: y - 8, width: 9, height: 9, rx: 2, fill: PALETTE[j % PALETTE.size]),
          tag.text(
            truncate(col.label.to_s, length: [(step / 6.5).floor, 3].max, omission: "…"),
            x: (x + 13).round(1),
            y: y,
            "font-size": 10,
            fill: "#52525b"
          )
        ]
      )
    end

    safe_join(items)
  end

  def bar_chart(summary, height, drill)
    split = summary.split?
    top = split ? 30 : 16
    bottom = height - 28
    max = summary.rows.map { |row| summary.row_totals[row.key].to_f }.max
    max = 1.0 if max <= 0
    slot = (WIDTH - 20).to_f / summary.rows.size
    width = [slot * 0.64, 60].min
    bars = summary.rows.each_with_index.map do |row, i|
      x = 10 + slot * i + (slot - width) / 2
      cursor = bottom
      segments = summary.cols.each_with_index.filter_map do |col, j|
        value = summary.cells[[row.key, col.key]]
        next if value.to_f <= 0
        size = (bottom - top) * value.to_f / max
        cursor -= size
        title = split ? "#{row.label} · #{col.label}: #{format_number(value)}" : "#{row.label}: #{format_number(value)}"
        rect = tag.rect(
          x: x.round(1),
          y: cursor.round(1),
          width: width.round(1),
          height: size.round(1),
          rx: 3,
          fill: PALETTE[(split ? j : i) % PALETTE.size]
        )
        svg_link(tag.g { safe_join([tag.title(title), rect]) }, target(drill, row, split ? col : nil))
      end

      safe_join(
        [
          *segments,
          tag.text(
            format_number(summary.row_totals[row.key]),
            x: (x + width / 2).round(1),
            y: (cursor - 4).round(1),
            "text-anchor": "middle",
            "font-size": 10,
            fill: "#52525b"
          ),
          (
            if labeled?(i, summary.rows.size)
              axis_text(row.label, (x + width / 2).round(1), bottom + 14, summary.rows.size)
            end
          )
        ].compact
      )
    end

    safe_join(
      [(legend(summary) if split), tag.line(x1: 10, y1: bottom, x2: WIDTH - 10, y2: bottom, stroke: "#e4e4e7"), *bars].compact
    )
  end

  def line_chart(summary, height, drill)
    split = summary.split?
    top = split ? 30 : 16
    bottom = height - 28
    values = summary.cols.flat_map { |col| summary.rows.map { |row| summary.cells[[row.key, col.key]].to_f } }
    max = values.max.to_f
    min = [values.min.to_f, 0].min
    range = max - min
    range = 1.0 if range <= 0
    step = summary.rows.size > 1 ? (WIDTH - 40).to_f / (summary.rows.size - 1) : 0
    lines = summary.cols.each_with_index.map do |col, j|
      color = PALETTE[j % PALETTE.size]
      points = summary.rows.each_with_index.map { |row, i|
        value = summary.cells[[row.key, col.key]].to_f
        [(20 + step * i).round(1), (bottom - (bottom - top) * (value - min) / range).round(1)]
      }
      path = points.map.with_index { |(x, y), i| "#{i.zero? ? "M" : "L"} #{x} #{y}" }.join(" ")
      dots = summary.rows.each_with_index.map do |row, i|
        x, y = points[i]
        value = summary.cells[[row.key, col.key]]
        title = split ? "#{row.label} · #{col.label}: #{format_number(value)}" : "#{row.label}: #{format_number(value)}"
        svg_link(
          tag.g { safe_join([tag.title(title), tag.circle(cx: x, cy: y, r: 3.5, fill: color)]) },
          target(drill, row, split ? col : nil)
        )
      end

      safe_join([tag.path(d: path, fill: "none", stroke: color, "stroke-width": 2, "stroke-linejoin": "round"), *dots])
    end

    labels = summary.rows.each_with_index.filter_map do |row, i|
      axis_text(row.label, (20 + step * i).round(1), bottom + 14, summary.rows.size) if labeled?(i, summary.rows.size)
    end

    safe_join(
      [
        (legend(summary) if split),
        tag.line(x1: 10, y1: bottom, x2: WIDTH - 10, y2: bottom, stroke: "#e4e4e7"),
        *lines,
        *labels
      ].compact
    )
  end

  def pie_chart(summary, height, drill)
    totals = summary.rows.map { |row| [row, summary.row_totals[row.key].to_f] }
    total = totals.sum(&:last)
    if total <= 0
      return tag.text(
        t("widgets.no_data"),
        x: WIDTH / 2,
        y: height / 2,
        "text-anchor": "middle",
        "font-size": 12,
        fill: "#a1a1aa"
      )
    end

    cy = height / 2
    r = [height / 2 - 12, 92].min
    cx = r + 28
    angle = -Math::PI / 2
    slices = totals.each_with_index.map do |(row, value), i|
      sweep = 2 * Math::PI * value / total
      x1 = cx + r * Math.cos(angle)
      y1 = cy + r * Math.sin(angle)
      angle += sweep
      x2 = cx + r * Math.cos(angle)
      y2 = cy + r * Math.sin(angle)
      d = sweep >= 2 * Math::PI - 0.0001 ? "M #{cx - r} #{cy} A #{r} #{r} 0 1 1 #{cx + r} #{cy} A #{r} #{r} 0 1 1 #{cx - r} #{cy}" : "M #{cx} #{cy} L #{x1.round(2)} #{y1.round(2)} A #{r} #{r} 0 #{sweep > Math::PI ? 1 : 0} 1 #{x2.round(2)} #{y2.round(2)} Z"
      slice = tag.path(d: d, fill: PALETTE[i % PALETTE.size], stroke: "#fff", "stroke-width": 1.5) {
        tag.title("#{row.label}: #{format_number(summary.row_totals[row.key])} (#{(100 * value / total).round}%)")
      }
      svg_link(slice, target(drill, row, nil))
    end

    legend = totals.first([(height - 16) / 20, 1].max).each_with_index.map do |(row, _), i|
      y = 28 + i * 20
      safe_join(
        [
          tag.rect(x: cx + r + 24, y: y - 9, width: 10, height: 10, rx: 2, fill: PALETTE[i % PALETTE.size]),
          tag.text(
            "#{truncate(row.label.to_s, length: 16, omission: "…")} · #{format_number(summary.row_totals[row.key])}",
            x: cx + r + 40,
            y: y,
            "font-size": 11,
            fill: "#3f3f46"
          )
        ]
      )
    end

    safe_join(slices + legend)
  end
end
