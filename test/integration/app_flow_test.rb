require "test_helper"

class AppFlowTest < ActionDispatch::IntegrationTest
  setup do
    @authors, @books = build_library
    @data = seed_library(Store::Eav.new, @authors, @books)
    @page = Page.create!(title: "Catalog")
    @table = @page
      .widgets
      .create!(
        kind: "table",
        meta_table: @books,
        x: 0,
        y: 0,
        w: 16,
        h: 10,
        settings: {
          "title" => "All books",
          "per_page" => 1,
          "can_edit" => "true",
          "can_delete" => "true",
          "search" => "true"
        }
      )
    @form = @page
      .widgets
      .create!(
        kind: "form",
        meta_table: @books,
        x: 16,
        y: 0,
        w: 8,
        h: 10,
        settings: {
          "field_ids" => [field(@books, "title").id, field(@books, "author").id],
          "success_message" => "Book added"
        }
      )
    @stat = @page
      .widgets
      .create!(
        kind: "stat",
        meta_table: @books,
        x: 0,
        y: 10,
        w: 6,
        h: 4,
        settings: {"aggregate" => "sum", "field_id" => field(@books, "pages").id}
      )
    @page.widgets.create!(kind: "text", x: 6, y: 10, w: 6, h: 4, settings: {"title" => "Welcome", "body" => "Hello"})
    Page.create!(title: "Staff", visibility: "managers")
    sign_in_as users(:member)
  end

  test "app root opens the first visible page" do
    get app_root_path

    assert_redirected_to app_page_path(@page)
  end

  test "page renders widgets with the designed layout" do
    get app_page_path(@page)

    assert_response :success
    assert_select "h3", text: "All books"
    assert_select "td", text: "Eugene Onegin"
    assert_select "td", text: "War and Peace", count: 0
    assert_select "div[style*='left:0.0%'][style*='width:66.66666666666667%'][style*='top:0px'][style*='height:320px']"
    assert_select "a", text: "1,465"
    assert_select "h3", text: "Welcome"
    assert_select "nav a", text: "Staff", count: 0
    get app_page_path(@page, "w#{@table.id}_page" => 2)

    assert_select "td", text: "War and Peace"
    get app_page_path(@page, "w#{@table.id}_q" => "peace")

    assert_select "td", text: "War and Peace"
  end

  test "managers-only pages are hidden from users" do
    get app_page_path(Page.last)

    assert_response :not_found
  end

  test "form widget creates records and shows errors inline" do
    post app_widget_records_path(@page, @form), params: {record: {title: "", author: @data[:tolstoy].key}}

    assert_response :unprocessable_entity
    assert_select "p", text: "Title is required"
    post app_widget_records_path(@page, @form), params: {record: {title: "Anna Karenina", author: @data[:tolstoy].key}}

    assert_redirected_to app_page_path(@page)
    follow_redirect!

    assert_select "p", text: "Book added"
    assert_equal 3, Store::Eav.new.count(@books)
  end

  test "table widget permissions" do
    get app_widget_edit_record_path(@page, @table, @data[:war].key)

    assert_response :success
    assert_select "input[name='record[title]'][value='War and Peace']"
    patch(
      app_widget_record_path(@page, @table, @data[:war].key),
      params: {record: {title: "War and Peace II", author: ""}}
    )

    assert_redirected_to app_page_path(@page)
    assert_nil Store::Eav.new.find(@books, @data[:war].key)["author"]
    delete app_widget_record_path(@page, @table, @data[:war].key)

    assert_nil Store::Eav.new.find(@books, @data[:war].key)
    @table.update!(settings: @table.settings.merge("can_delete" => "false"))
    delete app_widget_record_path(@page, @table, @data[:onegin].key)

    assert_redirected_to app_page_path(@page)
    assert Store::Eav.new.find(@books, @data[:onegin].key)
  end

  test "people reach only the records their blocks show" do
    get app_widget_records_path(@page, @form)

    assert_redirected_to app_page_path(@page)
    get app_widget_records_path(@page, @stat)

    assert_response :success
    novels = [{"field_id" => field(@books, "genre").id.to_s, "op" => "eq", "value" => "Novel"}]
    @table.update!(settings: @table.settings.merge("filters" => novels))
    get app_widget_edit_record_path(@page, @table, @data[:war].key)

    assert_response :success
    get app_widget_edit_record_path(@page, @table, @data[:onegin].key)

    assert_response :not_found
    patch app_widget_record_path(@page, @table, @data[:onegin].key), params: {record: {title: "Taken"}}

    assert_response :not_found
    delete app_widget_record_path(@page, @table, @data[:onegin].key)

    assert_response :not_found
    assert_equal "Eugene Onegin", Store::Eav.new.find(@books, @data[:onegin].key)["title"]
    probe = [{field_id: field(@books, "pages").id, op: "gt", value: "2000"}]
    get app_widget_records_path(@page, @table, drill: probe)

    assert_select "td", text: "War and Peace"
  end

  test "everything works the same when materialized" do
    Materializer::Apply.new.call
    get app_page_path(@page)

    assert_response :success
    assert_select "td", text: "Eugene Onegin"
    assert_select "a", text: "1,465"
    post app_widget_records_path(@page, @form), params: {record: {title: "Anna Karenina", author: @data[:tolstoy].key}}

    assert_redirected_to app_page_path(@page)
    assert_equal 3, Store::Sql.new.count(@books)
    Materializer::Revert.new.call

    assert_equal 3, Store::Eav.new.count(@books)
  end
end
