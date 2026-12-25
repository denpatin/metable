module Chart
  class Base
    INK = "#52525b".freeze

    delegate :tag, :safe_join, :truncate, :format_number, :t, to: :@view

    def initialize(view, summary, height:, drill: nil)
      @view = view
      @summary = summary
      @height = height
      @drill = drill
    end

    private

    attr_reader :height

    def rows = @summary.rows

    def cols = @summary.cols

    def split? = @summary.split?

    def value(row, col) = @summary.cells[[row.key, col.key]]

    def total(row) = @summary.row_totals[row.key]

    def top = split? ? 30 : 16

    def bottom = height - 28

    def title(row, col)
      name = split? ? "#{row.label} · #{col.label}" : row.label
      "#{name}: #{format_number(value(row, col))}"
    end

    def link(content, row, col = nil)
      url = target(row, col)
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

    def target(row, col)
      return nil if @drill.nil? || row.key == Store::OTHER || col&.key == Store::OTHER

      @drill.call(row.key, col ? col.key : :none)
    end

    def frame(marks)
      line = tag.line(x1: 10, y1: bottom, x2: WIDTH - 10, y2: bottom, stroke: "#e4e4e7")
      safe_join([(legend if split?), line, *marks].compact)
    end

    def label_step = (rows.size / 12.0).ceil

    def axis_text(index, x)
      return nil unless (index % label_step).zero?

      attributes = {x: x.round(1), y: bottom + 14, "text-anchor": "middle", "font-size": 10, fill: "#71717a"}
      tag.text(axis_label(rows[index].label.to_s), **attributes)
    end

    def axis_label(text)
      limit = [((WIDTH - 20.0) * label_step / rows.size / 6.2).floor, 4].max
      text = text.sub(%r{[\s./-]\d{4}\z}, "") if text.length > limit
      truncate(text, length: limit, omission: "…")
    end

    def legend
      step = (WIDTH - 20).to_f / cols.size
      items = cols.each_with_index.map do |col, i|
        x = 10 + (step * i)
        name = truncate(col.label.to_s, length: [(step / 6.5).floor, 3].max, omission: "…")
        safe_join(
          [
            tag.rect(x: x.round(1), y: 4, width: 9, height: 9, rx: 2, fill: Chart.color(i)),
            tag.text(name, x: (x + 13).round(1), y: 12, "font-size": 10, fill: INK)
          ]
        )
      end

      safe_join(items)
    end
  end
end
