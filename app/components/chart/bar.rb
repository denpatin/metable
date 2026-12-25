module Chart
  class Bar < Base
    def call = frame(rows.each_with_index.map { |row, i| bar(row, i) })

    private

    def slot = (WIDTH - 20).to_f / rows.size

    def width = [slot * 0.64, 60].min

    def peak = @peak ||= rows.map { |row| total(row).to_f }.max.then { |max| max.positive? ? max : 1.0 }

    def size(row, col) = (bottom - top) * value(row, col).to_f / peak

    def bar(row, index)
      left = 10 + (slot * index) + ((slot - width) / 2)
      middle = left + (width / 2)
      edge = bottom
      segments = cols.each_with_index.filter_map do |col, i|
        next unless value(row, col).to_f.positive?

        edge -= size(row, col)
        segment(row, col, x: left.round(1), y: edge.round(1), fill: Chart.color(split? ? i : index))
      end

      safe_join([*segments, caption(row, middle, edge), axis_text(index, middle)].compact)
    end

    def segment(row, col, **attributes)
      rect = tag.rect(width: width.round(1), height: size(row, col).round(1), rx: 3, **attributes)
      link(tag.g { safe_join([tag.title(title(row, col)), rect]) }, row, (col if split?))
    end

    def caption(row, middle, edge)
      attributes = {x: middle.round(1), y: (edge - 4).round(1), "text-anchor": "middle", "font-size": 10, fill: INK}
      tag.text(format_number(total(row)), **attributes)
    end
  end
end
