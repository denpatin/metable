module Store
  class Tally
    attr_reader :rows, :size, :sum, :min, :max

    def self.of(values) = values.each_with_object(new) { |value, tally| tally.add(value) }

    def self.totals(cells)
      cells.each_with_object(Hash.new { |hash, key| hash[key] = new }) do |(key, tally), out|
        out[yield(key)].merge(tally)
      end
    end

    def initialize(rows: 0, size: 0, sum: 0, min: nil, max: nil)
      @rows = rows
      @size = size
      @sum = sum || 0
      @min = min
      @max = max
    end

    def add(value)
      @rows += 1
      absorb(1, value, value, value) if value.is_a?(Numeric)
    end

    def merge(other)
      @rows += other.rows
      absorb(other.size, other.sum, other.min, other.max) if other.size.positive?
    end

    def value(op)
      case op
      when "count"
        rows
      when "avg"
        size.zero? ? nil : sum.to_d / size
      else
        public_send(op)
      end
    end

    private

    def absorb(size, sum, min, max)
      @size += size
      @sum += sum
      @min = min if @min.nil? || min < @min
      @max = max if @max.nil? || max > @max
    end
  end
end
