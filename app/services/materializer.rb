module Materializer
  class Error < StandardError
  end

  class Blocked < Error
    attr_reader :report

    def initialize(report)
      @report = report
      super(I18n.t("storage.blocked", count: report.invalid.size))
    end
  end
end
