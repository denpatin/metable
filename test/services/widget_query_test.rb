require "test_helper"

class WidgetQueryTest < ActiveSupport::TestCase
  setup do
    Current.session = users(:manager).sessions.create!
    @authors, @books = build_library
    @data = seed_library(Store::Eav.new, @authors, @books)
    @page = Page.create!(title: "Insights", period: "month")
  end

  def widget(kind, **settings) = @page.widgets.create!(kind: kind, meta_table: @books, settings: settings)

  def query(widget, period: Period.preset("month"))
    WidgetQuery.new(
      widget,
      store: Store::Eav.new,
      period: period,
      user: nil
    )
  end

  test "numbers compare with the previous period" do
    stat = widget("stat", "compare" => "true")

    assert_equal [2, 0], [query(stat).value, query(stat).previous]
    assert_nil query(stat, period: nil).previous
    sum = widget("stat", "aggregate" => "sum", "field_id" => field(@books, "pages").id.to_s, "date_field_id" => "none")

    assert_equal 1465, query(sum).value
  end

  test "answers are reused until something changes and never cross blocks, people or languages" do
    cache = ActiveSupport::Cache::MemoryStore.new
    Rails.stub(:cache, cache) do
      stat = widget("stat")

      assert_equal 2, query(stat).value
      Activity.latest_id

      assert_equal(0, queries { query(stat).value })
      chart = widget("chart", "group_field_id" => field(@books, "available").id.to_s)

      assert_equal %w[No Yes], query(chart).summary.rows.map(&:label).sort
      I18n.with_locale(:de) { assert_equal %w[Ja Nein], query(chart).summary.rows.map(&:label).sort }
      Store::Eav.new.create(@books, "title" => "Third")

      assert_equal 3, query(stat).value
      mine = widget("stat", "only_mine" => "true")
      seen = %i[manager admin].map do |name|
        WidgetQuery.new(mine, store: Store::Eav.new, period: nil, user: users(name)).value
      end

      assert_equal [3, 0], seen
    end
  end

  test "summaries follow the block kind" do
    genre = field(@books, "genre")
    chart = widget("chart", "group_field_id" => genre.id.to_s)

    assert_equal %w[Novel Poetry], query(chart).summary.rows.map(&:label)
    pivot = widget("pivot", "row_field_id" => genre.id.to_s, "col_field_id" => field(@books, "available").id.to_s)

    assert_predicate query(pivot).summary, :split?
    assert_nil query(widget("chart")).summary
  end

  test "journal blocks cover the period day by day and warm record labels" do
    latest = widget("latest", "limit" => "5")
    activities = query(latest).activities

    assert_equal 2, activities.size
    store = Store::Eav.new
    listed = WidgetQuery.new(latest, store: store, period: nil, user: nil).activities

    assert_equal(0, queries { listed.each { |a| store.label_for_key(a.meta_table, a.record_key) } })
    timeline = widget("timeline")
    days = query(timeline).per_day

    assert_equal Period.preset("month").days, days.size
    assert_equal 2, days.sum(&:last)
    assert_equal [Date.current], query(timeline, period: nil).per_day.map(&:first)
    assert_equal [["Manager", 2]], query(widget("people")).people
  end
end
