require "test_helper"

class DashboardFlowTest < ActionDispatch::IntegrationTest
  setup do
    @authors, @books = build_library
    @data = seed_library(Store::Eav.new, @authors, @books)
    @genre = field(@books, "genre")
    @available = field(@books, "available")
    @pages = field(@books, "pages")
    @page = Page.create!(title: "Insights", visibility: "managers", period: "year")
    @stat = @page
      .widgets
      .create!(
        kind: "stat",
        meta_table: @books,
        x: 0,
        y: 0,
        w: 6,
        h: 4,
        settings: {"title" => "Books", "compare" => "true"}
      )
    @chart = @page
      .widgets
      .create!(
        kind: "chart",
        meta_table: @books,
        x: 6,
        y: 0,
        w: 12,
        h: 8,
        settings: {
          "chart_type" => "bar",
          "group_field_id" => @genre.id.to_s,
          "series_field_id" => @available.id.to_s,
          "aggregate" => "sum",
          "field_id" => @pages.id.to_s
        }
      )
    @pivot = @page
      .widgets
      .create!(
        kind: "pivot",
        meta_table: @books,
        x: 0,
        y: 8,
        w: 12,
        h: 8,
        settings: {
          "row_field_id" => @genre.id.to_s,
          "col_field_id" => @available.id.to_s,
          "aggregate" => "sum",
          "field_id" => @pages.id.to_s
        }
      )
    @page.widgets.create!(kind: "latest", x: 12, y: 8, w: 6, h: 8, settings: {})
    @page.widgets.create!(kind: "people", x: 18, y: 8, w: 6, h: 8, settings: {})
    @page.widgets.create!(kind: "timeline", x: 0, y: 16, w: 12, h: 6, settings: {})
    @table = @page
      .widgets
      .create!(
        kind: "table",
        meta_table: @books,
        x: 12,
        y: 16,
        w: 12,
        h: 6,
        settings: {"only_mine" => "true", "date_field_id" => "none"}
      )
    sign_in_as users(:manager)
  end

  test "a dashboard follows the page period and drills into records" do
    get app_page_path(@page)

    assert_response :success
    assert_select "a.btn-primary", text: "This year"
    assert_select "input[type=date][name=from]"
    assert_select "svg rect", minimum: 3
    assert_select "svg g.drill[data-url*='drill']"
    assert_select "table td", text: "1,225"
    assert_select "td", text: "1,465"
    assert_select "th", text: "Total"
    assert_select "li", text: /added Book/
    assert_select "li", text: "Nothing happened yet."
    href = css_select("svg g.drill").first["data-url"]
    get app_page_path(@page, period: "custom", from: "2020-01-01", to: "2020-12-31")

    assert_select "p", text: "No data"
    assert_select "a", text: "0"
    assert_select "span.hint", text: /2020/
    get href

    assert_response :success
    assert_select "span.badge", text: "Genre: Novel"
    assert_select "span.badge", text: "Available: Yes"
    assert_select "span.badge", text: Date.current.year.to_s
    assert_select "td", text: "War and Peace"
    assert_select "td", text: "Eugene Onegin", count: 0
    assert_select "a", text: "Back to Insights"
  end

  test "number blocks compare with the previous period" do
    get app_page_path(@page, period: "today")

    assert_select "span", text: "▲ +2"
    assert_select "span", text: "vs. previous period (0)"
    get app_widget_path(@page, @stat, period: "today")

    assert_select "a", text: "2"
  end

  test "only-mine tables and smart filters" do
    get app_page_path(@page)

    assert_select "td", text: "No records"
    post studio_entity_records_path(@books), params: {record: {title: "Mine"}}
    get app_page_path(@page)

    assert_select "td", text: "Mine"
    assert_select "td", text: "War and Peace", count: 0
    patch(
      studio_page_widget_path(@page, @table),
      params: {
        settings: {
          only_mine: "false",
          date_field_id: "none",
          per_page: "10",
          filters: [{field_id: "added", op: "within", value: "", preset: "last_7"}, {field_id: "", op: "eq", value: ""}]
        }
      }
    )

    assert_equal [{"field_id" => "added", "op" => "within", "value" => "last_7"}], @table.reload.filters
    get builder_studio_page_path(@page, widget: @table.id)

    assert_select "select[name='settings[filters][][preset]'] option[selected][value=last_7]"
    assert_select "select[name='settings[filters][][op]'] option[selected][value=within]"
    assert_select "select[name='settings[date_field_id]'] option[selected][value=none]"
    get app_page_path(@page)

    assert_select "td", text: "War and Peace"
  end

  test "managers build an overview page in one click" do
    post overview_studio_entity_path(@books)
    page = Page.last

    assert_redirected_to builder_studio_page_path(page)
    assert_equal ["Overview: Book", "managers", "month"], [page.title, page.visibility, page.period]
    assert_equal %w[stat stat people chart chart latest table], page.widgets.order(:id).map(&:kind)
    get app_page_path(page)

    assert_response :success
    assert_select "a.btn-primary", text: "This month"
    assert_select "h3", text: "By month"
    assert_select "h3", text: "By Author"
    get studio_entities_path(entity: @books.id)

    assert_select "form[action='#{overview_studio_entity_path(@books)}']"
  end

  test "pivot and journal blocks are configured visually" do
    post studio_page_widgets_path(@page, kind: "pivot")
    widget = @page.widgets.last

    assert_equal [12, 10], [widget.w, widget.h]
    patch(
      studio_page_widget_path(@page, widget),
      params: {
        widget: {meta_table_id: @books.id},
        settings: {
          row_field_id: "added",
          col_field_id: @genre.id,
          bucket: "month",
          aggregate: "count",
          date_field_id: "none"
        }
      }
    )
    widget.reload

    assert_equal Store::ADDED, widget.row_field
    assert_equal @genre, widget.col_field
    assert_nil widget.date_field
    get builder_studio_page_path(@page, widget: widget.id)

    assert_select "select[name='settings[row_field_id]'] option[selected][value=added]"
    assert_select "div", text: /Date added · Genre · Count/
    get app_widget_path(@page, widget, period: "year")

    assert_select "table th", text: "Novel"
    assert_select "table td", text: I18n.l(Date.current, format: :month)
    post studio_page_widgets_path(@page, kind: "people")
    people = @page.widgets.last

    assert_nil people.meta_table
    patch(
      studio_page_widget_path(@page, people),
      params: {widget: {meta_table_id: @books.id}, settings: {action: "create"}}
    )

    assert_equal [@books, "create"], [people.reload.meta_table, people.journal_action]
    patch studio_page_widget_path(@page, people), params: {widget: {meta_table_id: ""}, settings: {action: "all"}}

    assert_nil people.reload.meta_table
    patch studio_page_path(@page), params: {page: {period: "quarter"}}

    assert_equal "quarter", @page.reload.period
    patch studio_page_path(@page), params: {page: {period: ""}}

    assert_nil @page.reload.period
    get app_page_path(@page)

    assert_select "input[type=date]", count: 0
  end
end
