module Chart
  class Line < Base
    def call
      lines = cols.each_with_index.map { |col, i| line(col, Chart.color(i)) }
      frame(lines + rows.each_index.filter_map { |i| axis_text(i, across(i)) })
    end

    private

    def bounds
      @bounds ||= begin
        min, max = rows.product(cols).map { |row, col| value(row, col).to_f }.minmax
        min = [min, 0].min
        [min, max > min ? max - min : 1.0]
      end
    end

    def across(index) = (20 + (rows.many? ? index * (WIDTH - 40).to_f / (rows.size - 1) : 0)).round(1)

    def level(amount)
      min, range = bounds
      (bottom - ((bottom - top) * (amount.to_f - min) / range)).round(1)
    end

    def line(col, color)
      points = rows.each_with_index.map { |row, i| [across(i), level(value(row, col))] }
      path = points.map { |point| point.join(" ") }.join(" L ")
      dots = rows.zip(points).map { |row, point| dot(row, col, point, color) }
      stroke = {fill: "none", stroke: color, "stroke-width": 2, "stroke-linejoin": "round"}
      safe_join([tag.path(d: "M #{path}", **stroke), *dots])
    end

    def dot(row, col, (left, top), color)
      circle = tag.circle(cx: left, cy: top, r: 3.5, fill: color)
      link(tag.g { safe_join([tag.title(title(row, col)), circle]) }, row, (col if split?))
    end
  end
end
