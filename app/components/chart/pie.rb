module Chart
  class Pie < Base
    FULL = 2 * Math::PI

    def call
      return empty unless sum.positive?

      angle = -Math::PI / 2
      slices = rows.each_with_index.map do |row, i|
        from = angle
        angle += FULL * total(row).to_f / sum
        slice(row, from, angle, Chart.color(i))
      end

      safe_join(slices + legend_items)
    end

    private

    def sum = @sum ||= rows.sum { |row| total(row).to_f }

    def middle = height / 2

    def radius = [middle - 12, 92].min

    def center = radius + 28

    def empty
      attributes = {x: WIDTH / 2, y: middle, "text-anchor": "middle", "font-size": 12, fill: "#a1a1aa"}
      tag.text(t("widgets.no_data"), **attributes)
    end

    def slice(row, from, to, color)
      share = (100 * total(row).to_f / sum).round
      shape = tag.path(d: outline(from, to), fill: color, stroke: "#fff", "stroke-width": 1.5) do
        tag.title("#{row.label}: #{format_number(total(row))} (#{share}%)")
      end

      link(shape, row)
    end

    def outline(from, to)
      return circle if to - from >= FULL - 0.0001

      large = to - from > Math::PI ? 1 : 0
      "M #{center} #{middle} L #{edge(from)} A #{radius} #{radius} 0 #{large} 1 #{edge(to)} Z"
    end

    def circle
      left = "#{center - radius} #{middle}"
      arc = "A #{radius} #{radius} 0 1 1"
      "M #{left} #{arc} #{center + radius} #{middle} #{arc} #{left}"
    end

    def edge(angle)
      "#{(center + (radius * Math.cos(angle))).round(2)} #{(middle + (radius * Math.sin(angle))).round(2)}"
    end

    def legend_items
      left = center + radius + 24
      rows.first([(height - 16) / 20, 1].max).each_with_index.map do |row, i|
        y = 28 + (i * 20)
        name = truncate(row.label.to_s, length: 16, omission: "…")
        text = tag.text("#{name} · #{format_number(total(row))}", x: left + 16, y: y, "font-size": 11, fill: "#3f3f46")
        safe_join([tag.rect(x: left, y: y - 9, width: 10, height: 10, rx: 2, fill: Chart.color(i)), text])
      end
    end
  end
end
