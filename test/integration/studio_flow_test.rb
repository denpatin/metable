require "test_helper"

class StudioFlowTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:manager) }

  test "modeling entities, parameters and links" do
    post studio_entities_path, params: {meta_table: {label: "Author"}}
    author = MetaTable.last

    assert_redirected_to studio_entities_path(entity: author.id)
    post studio_entities_path, params: {meta_table: {label: "Book"}}
    book = MetaTable.last
    post studio_entity_fields_path(book), params: {meta_field: {label: "Title", field_type: "text", required: "1"}}
    post(
      studio_entity_fields_path(book),
      params: {meta_field: {label: "Genre", field_type: "choice", choices_text: "Novel\nPoetry"}}
    )
    post(
      studio_entity_fields_path(book),
      params: {meta_field: {label: "Author", field_type: "reference", target_table_id: author.id}}
    )

    assert_equal %w[title genre author], book.fields.map(&:name)
    assert_equal author, book.fields.last.relation.target_table
    get studio_entities_path(entity: book.id)

    assert_response :success
    assert_select "aside a", text: /Book/
    assert_select "h3", text: "What you record about each Book"
    assert_select "li", text: /Genre.*one of: Novel, Poetry/m
    assert_select "li", text: /Author.*pick from Authors/m
    get studio_entities_path(entity: author.id)

    assert_select "li", text: /Books link here through “Author”/
    patch move_studio_entity_field_path(book, book.fields.last, direction: "up")

    assert_equal %w[title author genre], book.fields.reload.map(&:name)
    delete studio_entity_field_path(book, book.fields.first)

    assert_equal %w[author genre], book.fields.reload.map(&:name)
    delete studio_entity_path(author)

    assert_equal %w[genre], book.fields.reload.map(&:name)
  end

  test "data browser" do
    authors, books = build_library
    data = seed_library(Store::Eav.new, authors, books)
    get studio_entity_records_path(books)

    assert_response :success
    assert_select "td", text: "War and Peace"
    assert_select "td", text: "Tolstoy"
    get studio_entity_records_path(books, q: "onegin")

    assert_select "td", text: "Eugene Onegin"
    assert_select "td", text: "War and Peace", count: 0
    post studio_entity_records_path(books), params: {record: {title: "", pages: "x"}}

    assert_response :unprocessable_entity
    assert_select "p", text: "Title is required"
    patch studio_entity_record_path(books, data[:war].key), params: {record: {title: "War & Peace"}}

    assert_redirected_to studio_entity_records_path(books)
    assert_equal "War & Peace", Store::Eav.new.find(books, data[:war].key)["title"]
  end

  test "pages and widgets" do
    _, books = build_library
    post studio_pages_path, params: {page: {title: "Catalog"}}
    page = Page.last

    assert_redirected_to builder_studio_page_path(page)
    assert_equal "catalog", page.slug
    post studio_page_widgets_path(page, kind: "table")
    table = page.widgets.last

    assert_equal "table", table.kind
    post studio_page_widgets_path(page, kind: "form")
    post studio_page_widgets_path(page, kind: "stat")
    post studio_page_widgets_path(page, kind: "text")

    assert_equal 4, page.widgets.count
    assert_equal [0, 12, 24, 28], page.widgets.order(:id).map(&:y)
    patch(
      studio_page_widget_path(page, table),
      params: {
        widget: {meta_table_id: books.id},
        settings: {
          title: "Books",
          per_page: 5,
          field_ids: ["", field(books, "title").id],
          filters: [
            {field_id: field(books, "genre").id, op: "eq", value: "Novel"},
            {field_id: "", op: "eq", value: ""}
          ],
          can_delete: "true"
        }
      }
    )
    table.reload

    assert_equal books, table.meta_table
    assert_equal [field(books, "title")], table.fields
    assert_equal 5, table.per_page
    assert_equal 1, table.filters.size
    assert table.allows?(:delete)
    patch layout_studio_page_path(page), params: {widgets: [{id: table.id, x: 2, y: 3, w: 6, h: 9}]}, as: :json

    assert_response :no_content
    assert_equal [2, 3, 6, 9], table.reload.values_at(:x, :y, :w, :h)
    get builder_studio_page_path(page, widget: table.id)

    assert_response :success
    assert_select ".grid-stack-item", 4
    assert_select "input[name='settings[title]'][value=Books]"
    delete studio_page_widget_path(page, table)

    assert_equal 3, page.widgets.count
    patch studio_page_path(page), params: {page: {visibility: "managers", title: "Staff"}}

    assert_equal %w[managers Staff], page.reload.values_at(:visibility, :title)
  end

  test "database page and mode switching" do
    authors, books = build_library
    seed_library(Store::Eav.new, authors, books)
    get studio_database_path

    assert_response :success
    assert_select "h2", text: "Storage: flexible"
    assert_select "span", text: "mt_book"
    perform_enqueued_jobs { post materialize_studio_database_path }

    assert_redirected_to studio_database_path
    assert_predicate DataMode, :materialized?
    get studio_database_path

    assert_select "h2", text: "Storage: real tables"
    get studio_entity_records_path(books)

    assert_select "td", text: "War and Peace"
    perform_enqueued_jobs { post revert_studio_database_path }

    assert_not DataMode.materialized?
    assert_equal 2, Store::Eav.new.count(books)
  end

  test "preflight blocks broken values" do
    authors, books = build_library
    data = seed_library(Store::Eav.new, authors, books)
    MetaValue
      .find_by(
        meta_field_id: field(books, "pages").id,
        meta_record: MetaRecord.find_by(meta_table: books, key: data[:war].key)
      )
      .update!(value: "many")
    get studio_database_path

    assert_select "button[disabled]", text: "Apply"
    assert_select "li", text: /many/
    perform_enqueued_jobs { post materialize_studio_database_path }

    assert_not DataMode.materialized?
    perform_enqueued_jobs { post materialize_studio_database_path(force: true) }

    assert_predicate DataMode, :materialized?
  end
end
