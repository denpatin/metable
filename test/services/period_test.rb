require "test_helper"

class PeriodTest < ActiveSupport::TestCase
  def bounds(period) = [period.from, period.to]

  test "presets, buckets and custom ranges" do
    travel_to Time.zone.local(2026, 3, 18, 12) do
      assert_equal [Date.new(2026, 3, 1), Date.new(2026, 3, 31)], bounds(Period.preset("month"))
      assert_equal [Date.new(2026, 1, 1), Date.new(2026, 3, 31)], bounds(Period.preset("quarter"))
      assert_equal [Date.new(2026, 2, 17), Date.new(2026, 3, 18)], bounds(Period.preset("last_30"))
      assert_equal [Date.new(2026, 2, 1), Date.new(2026, 2, 28)], bounds(Period.preset("month").previous)
      assert_equal 31, Period.preset("month").days
    end

    assert_equal [Date.new(2025, 12, 1), Date.new(2025, 12, 31)], bounds(Period.bucket("2025-12"))
    assert_equal [Date.new(2025, 1, 1), Date.new(2025, 12, 31)], bounds(Period.parse("2025"))
    assert_equal Date.new(2025, 5, 6), Period.parse("2025-05-06").to
    assert_nil Period.parse("soon")
    assert_nil Period.parse("2025-13")
    custom = Period.custom("2026-03-10", "2026-03-01")
    assert_equal [Date.new(2026, 3, 1), Date.new(2026, 3, 10), "custom"], [custom.from, custom.to, custom.key]
    assert_nil Period.custom("2026-03-01", "")
  end

  test "covers dates and times and reads page params" do
    period = Period.bucket("2026-03")
    assert period.cover?(Date.new(2026, 3, 31))
    assert period.cover?(Time.zone.local(2026, 3, 31, 23, 59))
    assert_not period.cover?(Time.zone.local(2026, 4, 1, 0, 0))
    assert_not period.cover?(nil)
    assert_equal "Mar 2026", period.label
    assert_equal "2026", Period.parse("2026").label
    params = ActionController::Parameters.new(period: "custom", from: "2026-01-05", to: "2026-01-09")
    assert_equal 5, Period.from_params(params, default: "month").days
    assert_equal "month", Period.from_params(ActionController::Parameters.new(period: "nope"), default: "month").key
    assert_equal "week", Period.from_params(ActionController::Parameters.new(period: "week"), default: "month").key
  end
end
