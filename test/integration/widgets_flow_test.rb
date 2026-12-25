require "test_helper"

class WidgetsFlowTest < ActionDispatch::IntegrationTest
  setup do
    @authors, @books = build_library
    @data = seed_library(Store::Eav.new, @authors, @books)
    @page = Page.create!(title: "Dashboard")
    @other = Page.create!(title: "Elsewhere")
    @chart = @page
      .widgets
      .create!(
        kind: "chart",
        meta_table: @books,
        x: 0,
        y: 0,
        w: 6,
        h: 8,
        settings: {
          "title" => "Pages by author",
          "chart_type" => "bar",
          "group_field_id" => field(@books, "author").id,
          "aggregate" => "sum",
          "field_id" => field(@books, "pages").id,
          "refresh" => "30"
        }
      )
    @pie = @page
      .widgets
      .create!(
        kind: "chart",
        meta_table: @books,
        x: 6,
        y: 0,
        w: 6,
        h: 8,
        settings: {"chart_type" => "pie", "group_field_id" => field(@books, "genre").id}
      )
    @line = @page
      .widgets
      .create!(
        kind: "chart",
        meta_table: @books,
        x: 0,
        y: 8,
        w: 6,
        h: 8,
        settings: {"chart_type" => "line", "group_field_id" => field(@books, "added_at").id, "bucket" => "month"}
      )
    @live = @page
      .widgets
      .create!(
        kind: "live",
        x: 6,
        y: 8,
        w: 3,
        h: 3,
        settings: {
          "title" => "USD",
          "url" => "https://example.test/rates.json",
          "path" => "rates.USD",
          "refresh" => "60"
        }
      )
    @page
      .widgets
      .create!(
        kind: "image",
        x: 9,
        y: 8,
        w: 3,
        h: 3,
        settings: {"url" => "https://example.test/pic.png", "title" => "Cover"}
      )
    @page
      .widgets
      .create!(kind: "link", x: 6, y: 11, w: 3, h: 2, settings: {"title" => "Go", "page_slug" => @other.slug})
    ExternalSource.reset!
  end

  test "charts, live values, images and buttons render for users" do
    sign_in_as users(:member)
    ExternalSource.stub(:fetch, -> (_) { {"rates" => {"USD" => 1.0825}} }) do
      get app_page_path(@page)
    end

    assert_response :success
    assert_select "svg[aria-label='Tolstoy: 1,225, Pushkin: 240']"
    assert_select "svg rect", minimum: 2
    assert_select "svg path", minimum: 3
    assert_select "svg circle", minimum: 1
    assert_select "turbo-frame[data-controller=refresh][data-refresh-interval-value='30']"
    assert_select "p", text: "1.08"
    assert_select "img[src='https://example.test/pic.png']"
    assert_select "a.btn[href='#{app_page_path(@other)}']", text: "Go"
  end

  test "a widget can be fetched alone for refresh" do
    sign_in_as users(:member)
    get app_widget_path(@page, @chart)

    assert_response :success
    assert_select "turbo-frame##{dom_id(@chart)} svg"
    get app_widget_path(@page, @page.widgets.find_by(kind: "image"))

    assert_select "img"
  end

  test "live widget reports fetch errors instead of failing" do
    sign_in_as users(:member)
    ExternalSource.stub(:fetch, -> (_) { raise ExternalSource::Error, "HTTP 503" }) do
      get app_page_path(@page)
    end

    assert_select "p", text: "HTTP 503"
  end

  test "managers configure charts and live values visually" do
    sign_in_as users(:manager)
    post studio_page_widgets_path(@page, kind: "chart")
    widget = @page.widgets.last

    assert_equal [12, 10], [widget.w, widget.h]
    patch(
      studio_page_widget_path(@page, widget),
      params: {
        widget: {meta_table_id: @books.id},
        settings: {
          title: "Genres",
          chart_type: "pie",
          group_field_id: field(@books, "genre").id,
          aggregate: "count",
          bucket: "month",
          limit: "5",
          refresh: "15"
        }
      }
    )
    widget.reload

    assert_equal "pie", widget.chart_type
    assert_equal field(@books, "genre"), widget.group_field
    assert_equal 5, widget.limit
    assert_equal 15, widget.refresh
    ExternalSource.stub(:fetch, -> (_) { {"rates" => {"USD" => 1.08, "EUR" => 0.9}} }) do
      get builder_studio_page_path(@page, widget: @live.id)
    end

    assert_response :success
    assert_select "select[name='settings[path]'] option[value='rates.EUR']"
    get builder_studio_page_path(@page, widget: widget.id)

    assert_select "select[name='settings[chart_type]'] option[selected][value=pie]"
    post studio_page_widgets_path(@page, kind: "link")

    assert_equal "link", @page.widgets.last.kind
  end

  test "computed parameter in a table and a form" do
    sign_in_as users(:manager)
    post(
      studio_entity_fields_path(@books),
      params: {
        meta_field: {
          label: "Doubled",
          field_type: "computed",
          formula_left: field(@books, "pages").id,
          formula_op: "*",
          formula_constant: "2"
        }
      }
    )
    doubled = @books.fields.reload.last

    assert_predicate doubled, :computed?
    table = @page
      .widgets
      .create!(
        kind: "table",
        meta_table: @books,
        x: 0,
        y: 20,
        w: 12,
        h: 6,
        settings: {"per_page" => 10, "can_edit" => "true"}
      )
    form = @page.widgets.create!(kind: "form", meta_table: @books, x: 0, y: 26, w: 6, h: 6, settings: {})
    get app_page_path(@page)

    assert_select "th", text: "Doubled"
    assert_select "td", text: "2,450"
    assert_select "input[name='record[doubled]']", count: 0
    assert_not_includes form.fields, doubled
    get app_widget_edit_record_path(@page, table, @data[:war].key)

    assert_select "label", text: /Doubled/, count: 0
    get studio_entities_path(entity: @books.id)

    assert_select "span", text: "calculated: Pages times 2"
  end
end
