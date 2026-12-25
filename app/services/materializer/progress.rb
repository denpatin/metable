module Materializer
  module Progress
    def on_progress(&block)
      @listener = block
      self
    end

    private

    def track(total)
      @total = [total, 1].max
      @passed = 0
    end

    def advance(rows)
      @passed += rows
      @listener&.call([(@passed * 99) / @total, 99].min)
    end
  end
end
