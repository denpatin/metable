module StoreBehavior
  def test_create_returns_typed_rows_with_sequential_keys
    data = seed_library(store, @authors, @books)

    assert_equal([1, 2], [data[:tolstoy].key, data[:pushkin].key])
    assert_equal([1, 2], [data[:war].key, data[:onegin].key])
    war = store.find(@books, 1)

    assert_equal("War and Peace", war["title"])
    assert_equal(1225, war["pages"])
    assert_equal(BigDecimal("19.99"), war["price"])
    assert(war["available"])
    assert_equal("Novel", war["genre"])
    assert_equal(Time.utc(2026, 1, 2, 10), war["added_at"])
    assert_equal(1, war["author"])
    assert_nil(store.find(@books, 2)["added_at"])
  end

  def test_validation_errors
    result = store.create(@books, "title" => "", "pages" => "abc", "genre" => "Drama", "author" => "99")

    assert_not(result.ok?)
    assert_equal("is required", result.errors["title"])
    assert_equal("must be a whole number", result.errors["pages"])
    assert_equal("is not one of the choices", result.errors["genre"])
    assert_equal("points to a missing record", result.errors["author"])
    assert_equal(0, store.count(@books))
  end

  def test_update_and_destroy
    data = seed_library(store, @authors, @books)
    result = store.update(@books, data[:war].key, "pages" => "1300", "available" => "false")

    assert_predicate(result, :ok?)
    row = store.find(@books, data[:war].key)

    assert_equal(1300, row["pages"])
    assert_not(row["available"])
    assert_equal("War and Peace", row["title"])
    assert(store.destroy(@books, data[:war].key))
    assert_nil(store.find(@books, data[:war].key))
    assert_not(store.destroy(@books, data[:war].key))
  end

  def test_destroying_a_target_nullifies_links
    data = seed_library(store, @authors, @books)
    store.destroy(@authors, data[:tolstoy].key)

    assert_nil(store.find(@books, data[:war].key)["author"])
    assert_equal(data[:pushkin].key, store.find(@books, data[:onegin].key)["author"])
  end

  def test_pagination_and_sort
    6.times { |i| store.create(@authors, "name" => "Author #{i}", "born" => "19#{50 + i}-01-01") }
    page = store.list(@authors, page: 2, per: 4)

    assert_equal(6, page.total)
    assert_equal(2, page.pages)
    assert_equal([2, 1], page.rows.map(&:key))
    asc = store.list(@authors, per: 10, sort: {"field_id" => field(@authors, "born").id, "dir" => "asc"})

    assert_equal((1..6).to_a, asc.rows.map(&:key))
    desc = store.list(@authors, per: 10, sort: {"field_id" => field(@authors, "name").id, "dir" => "desc"})

    assert_equal((1..6).to_a.reverse, desc.rows.map(&:key))
  end

  def test_filters_and_search
    data = seed_library(store, @authors, @books)
    pages = field(@books, "pages").id
    genre = field(@books, "genre").id
    added = field(@books, "added_at").id

    assert_equal(
      [data[:war].key],
      store.list(@books, filters: [{"field_id" => pages, "op" => "gt", "value" => "1000"}]).rows.map(&:key)
    )
    assert_equal(
      [data[:onegin].key],
      store.list(@books, filters: [{"field_id" => genre, "op" => "eq", "value" => "Poetry"}]).rows.map(&:key)
    )
    assert_equal(
      [data[:onegin].key],
      store.list(@books, filters: [{"field_id" => genre, "op" => "ne", "value" => "Novel"}]).rows.map(&:key)
    )
    assert_equal(
      [data[:onegin].key],
      store.list(@books, filters: [{"field_id" => added, "op" => "empty"}]).rows.map(&:key)
    )
    assert_equal(
      [data[:war].key],
      store.list(@books, filters: [{"field_id" => added, "op" => "present"}]).rows.map(&:key)
    )
    assert_equal(
      [data[:war].key],
      store
        .list(@books, filters: [{"field_id" => field(@books, "title").id, "op" => "contains", "value" => "peace"}])
        .rows
        .map(&:key)
    )
    assert_equal([data[:onegin].key], store.list(@books, search: "onegin").rows.map(&:key))
    assert_equal(1, store.count(@books, filters: [{"field_id" => genre, "op" => "eq", "value" => "Novel"}]))
  end

  def test_aggregates
    seed_library(store, @authors, @books)
    price = field(@books, "price")
    pages = field(@books, "pages")

    assert_equal(2, store.aggregate(@books, "count", nil))
    assert_equal(BigDecimal("29.49"), store.aggregate(@books, "sum", price))
    assert_equal(1225, store.aggregate(@books, "max", pages))
    assert_equal(240, store.aggregate(@books, "min", pages))
    assert_in_delta(732.5, store.aggregate(@books, "avg", pages).to_f, 0.001)
    assert_equal(
      0,
      store.aggregate(@books, "sum", price, filters: [{"field_id" => pages.id, "op" => "gt", "value" => "5000"}])
    )
  end

  def test_labels
    data = seed_library(store, @authors, @books)

    assert_equal("Tolstoy", store.label_for(data[:tolstoy]))
    assert_equal("Tolstoy", store.label_for_key(@authors, data[:tolstoy].key))
    assert_equal("#42", store.label_for_key(@authors, 42))
    assert_equal({1 => "Tolstoy", 2 => "Pushkin"}, store.labels_for(@authors))
    visits = MetaTable.create!(label: "Visit")
    MetaField.create!(meta_table: visits, label: "On", field_type: "date")
    MetaField.create!(meta_table: visits, label: "Note", field_type: "text")
    visits.reload
    dated = store.create(visits, "on" => Date.current.iso8601).row
    noted = store.create(visits, "on" => Date.current.iso8601, "note" => "Follow-up").row

    assert_equal({dated.key => I18n.l(Date.current), noted.key => "Follow-up"}, store.labels_for(visits))
  end
end

module StoreBehavior
  def test_activity_log_and_undo
    data = seed_library(store, @authors, @books)
    created = Activity.for_record(@books, data[:war].key).where(action: "create").first

    assert_equal([nil, "War and Peace"], created.diff["title"])
    store.update(@books, data[:war].key, "pages" => "1300", "title" => "War and Peace")
    updated = Activity.for_record(@books, data[:war].key).recent.first

    assert_equal("update", updated.action)
    assert_equal({"pages" => %w[1225 1300]}, updated.diff)
    assert_predicate(updated.undo(store), :ok?)
    assert_equal(1225, store.find(@books, data[:war].key)["pages"])
    assert_equal("restore", Activity.for_record(@books, data[:war].key).recent.first.action)
    store.destroy(@books, data[:war].key)
    destroyed = Activity.for_record(@books, data[:war].key).recent.first

    assert_equal("destroy", destroyed.action)
    assert_equal(["War and Peace", nil], destroyed.diff["title"])
    assert_predicate(destroyed.undo(store), :ok?)
    row = store.find(@books, data[:war].key)

    assert_equal("War and Peace", row["title"])
    assert_equal(data[:tolstoy].key, row["author"])
    assert_equal(BigDecimal("19.99"), row["price"])
    assert_not(destroyed.undo(store).ok?)
    assert_equal(3, store.create(@books, "title" => "Next").row.key)
  end

  def test_series
    seed_library(store, @authors, @books)
    genre = field(@books, "genre")
    author = field(@books, "author")
    available = field(@books, "available")
    added = field(@books, "added_at")
    pages = field(@books, "pages")

    assert_equal([["Novel", 1], ["Poetry", 1]], store.series(@books, genre, "count", nil))
    assert_equal([["Tolstoy", 1225], ["Pushkin", 240]], store.series(@books, author, "sum", pages))
    assert_equal([["Yes", 1225], ["No", 240]], store.series(@books, available, "max", pages))
    assert_equal([["Jan 2026", 1]], store.series(@books, added, "count", nil, bucket: "month"))
    assert_equal([["Jan 2", 1225]], store.series(@books, added, "sum", pages, bucket: "day"))
    assert_equal(
      [["Novel", 1]],
      store.series(@books, genre, "count", nil, filters: [{"field_id" => pages.id, "op" => "gt", "value" => "1000"}])
    )
    assert_equal([["Novel", 1], ["Other", 1]], store.series(@books, genre, "count", nil, limit: 1))
  end

  def test_summaries_periods_and_mine
    data = seed_library(store, @authors, @books)
    genre = field(@books, "genre")
    available = field(@books, "available")
    pages = field(@books, "pages")
    added = field(@books, "added_at")
    summary = store.summarize(@books, genre, available, "sum", pages)

    assert_equal(%w[Novel Poetry], summary.rows.map(&:label))
    assert_equal(%w[Yes No], summary.cols.map(&:label))
    assert_equal(1225, summary.cells[["Novel", true]])
    assert_nil(summary.cells[["Novel", false]])
    assert_equal({"Novel" => 1225, "Poetry" => 240}, summary.row_totals)
    assert_equal(1465, summary.total)
    assert_predicate(summary, :split?)
    top = store.summarize(@books, genre, nil, "count", nil, limit: 1)

    assert_equal(%w[Novel Other], top.rows.map(&:label))
    assert_equal(1, top.cells[[Store::OTHER, nil]])
    assert_not(top.split?)
    assert_equal([[I18n.l(Date.current, format: :month), 2]], store.series(@books, Store::ADDED, "count", nil))
    january = [{"field_id" => added.id, "op" => "within", "value" => "2026-01"}]

    assert_equal([data[:war].key], store.list(@books, filters: january).rows.map(&:key))
    assert_equal(1, store.count(@books, filters: january))
    assert_equal(0, store.count(@books, filters: [{"field_id" => added.id, "op" => "within", "value" => "2025"}]))
    today = [{"field_id" => "added", "op" => "within", "value" => Period.preset("today")}]

    assert_equal(2, store.count(@books, filters: today))
    assert_equal(0, store.count(@books, filters: [{"field_id" => "added", "op" => "within", "value" => "yesterday"}]))
    Current.session = users(:manager).sessions.create!
    own = store.create(@books, "title" => "Mine", "pages" => "240").row
    mine = [{"op" => "mine", "value" => users(:manager).id}]

    assert_equal([own.key], store.list(@books, filters: mine).rows.map(&:key))
    assert_equal(0, store.count(@books, filters: [{"op" => "mine", "value" => users(:admin).id}]))
    assert_equal(0, store.count(@books, filters: [{"op" => "mine", "value" => ""}]))
    assert_equal(240, store.aggregate(@books, "sum", pages, filters: mine))
  end

  def test_summaries_bucket_times_in_the_company_time_zone
    seed_library(store, @authors, @books)
    added = field(@books, "added_at")
    born = field(@authors, "born")
    Time.use_zone("Asia/Taipei") do
      store.create(@books, "title" => "New Year", "added_at" => "2025-12-31T17:00:00Z", "pages" => "10")

      assert_equal([["Jan 2026", 2]], store.series(@books, added, "count", nil))
      assert_equal(
        [["Jan 1", 10], ["Jan 2", 1225]],
        store.series(@books, added, "sum", field(@books, "pages"), bucket: "day")
      )
      assert_equal([["1799", 1], ["1828", 1]], store.series(@authors, born, "count", nil, bucket: "year"))
      by_genre = store.summarize(@books, added, field(@books, "genre"), "avg", field(@books, "price"))

      assert_equal(BigDecimal("19.99"), by_genre.cells[[Date.new(2026, 1, 1), "Novel"]])
      assert_equal(BigDecimal("19.99"), by_genre.total)
    end
  end

  def test_find_within_respects_filters
    data = seed_library(store, @authors, @books)
    novels = [{"field_id" => field(@books, "genre").id, "op" => "eq", "value" => "Novel"}]

    assert_equal(data[:war].key, store.find_within(@books, data[:war].key.to_s, novels).key)
    assert_nil(store.find_within(@books, data[:onegin].key, novels))
  end

  def test_computed_parameters
    data = seed_library(store, @authors, @books)
    pages = field(@books, "pages")
    price = field(@books, "price")
    added = field(@books, "added_at")
    per_page = MetaField.create!(
      meta_table: @books,
      label: "Price per page",
      field_type: "computed",
      formula_left: price.id,
      formula_op: "/",
      formula_right: pages.id
    )
    doubled = MetaField.create!(
      meta_table: @books,
      label: "Doubled",
      field_type: "computed",
      formula_left: pages.id,
      formula_op: "*",
      formula_constant: 2
    )
    due = MetaField.create!(
      meta_table: @books,
      label: "Due",
      field_type: "computed",
      formula_left: added.id,
      formula_op: "+",
      formula_constant: 14
    )
    @books.reload
    war = store.find(@books, data[:war].key)

    assert_equal(BigDecimal("0.02"), war["price_per_page"])
    assert_equal(2450, war["doubled"])
    assert_equal(Date.new(2026, 1, 16), war["due"])
    assert_nil(store.find(@books, data[:onegin].key)["due"])
    assert_equal("Price divided by Pages", per_page.formula_text)
    result = store.update(@books, data[:war].key, "doubled" => "5", "pages" => "100")

    assert_predicate(result, :ok?)
    assert_equal(200, store.find(@books, data[:war].key)["doubled"])
    page = store.list(@books, sort: {"field_id" => doubled.id, "dir" => "asc"})

    assert_equal(2, page.total)
    assert_nil(Activity.recent.first.diff["doubled"])
    assert_equal(
      [pages, price, added].map(&:id).sort,
      @books.stored_fields.map(&:id).intersection([pages, price, added].map(&:id)).sort
    )
    assert_equal(3, @books.fields.count(&:computed?))
    due.destroy!

    assert_equal(2, @books.reload.fields.count(&:computed?))
  end

  def test_filters_combine_sql_and_in_memory_predicates
    data = seed_library(store, @authors, @books)
    pages = field(@books, "pages")
    price = field(@books, "price")
    genre = field(@books, "genre")
    novels = {"field_id" => genre.id, "op" => "eq", "value" => "Novel"}
    long = {"field_id" => pages.id, "op" => "gt", "value" => "1000"}
    short = {"field_id" => pages.id, "op" => "lt", "value" => "1000"}

    assert_equal([data[:war].key], store.list(@books, filters: [novels, long], search: "war").rows.map(&:key))
    assert_equal(1, store.count(@books, filters: [novels, long]))
    assert_equal(0, store.count(@books, filters: [novels, long, short]))
    assert_equal(BigDecimal("19.99"), store.aggregate(@books, "sum", price, filters: [novels, long]))
    assert_equal([["Novel", 1]], store.series(@books, genre, "count", nil, filters: [long]))
    assert_equal([], store.list(@books, filters: [long], search: "onegin").rows)
    assert_equal([], store.list(@authors, search: "tolstoy").rows.map(&:key).reject { |k| k == data[:tolstoy].key })
  end

  def test_sorting_keeps_missing_values_last_when_ascending
    data = seed_library(store, @authors, @books)
    blank = store.create(@books, "title" => "Blank").row
    added = field(@books, "added_at")
    asc = store.list(@books, sort: {"field_id" => added.id, "dir" => "asc"}).rows.map(&:key)
    desc = store.list(@books, sort: {"field_id" => added.id, "dir" => "desc"}).rows.map(&:key)

    assert_equal(data[:war].key, asc.first)
    assert_equal(data[:war].key, desc.last)
    assert_equal([blank.key, data[:onegin].key].sort, asc.last(2).sort)
    titles = store.list(@books, sort: {"field_id" => field(@books, "title").id, "dir" => "asc"}).rows.pluck("title")

    assert_equal(["Blank", "Eugene Onegin", "War and Peace"], titles)
  end

  def test_pages_load_only_their_rows_and_labels_in_bulk
    data = seed_library(store, @authors, @books)
    6.times { |i| store.create(@authors, "name" => "Author #{i}") }

    assert_operator(queries { store.list(@authors, page: 2, per: 4) }, :<=, 4)
    page = store.list(@books, per: 10)

    assert_equal(0, queries { page.rows.each { |row| store.label_for_key(@authors, row["author"]) } })
    assert_equal("Tolstoy", store.label_for_key(@authors, data[:tolstoy].key))
    assert_equal(1, queries { store.warm_labels(@authors, [42, 43]) })
    assert_equal(0, queries { store.label_for_key(@authors, 42) })
    assert_equal("#42", store.label_for_key(@authors, 42))
  end

  def test_each_row_streams_everything
    seed_library(store, @authors, @books)
    keys = []
    store.each_row(@books) { |row| keys << row.key }

    assert_equal([1, 2], keys.sort)
  end
end

module StoreBehavior
  def test_everyday_types_round_trip_and_validate
    author = store.create(@authors, "name" => "Lem", "email" => " LEM@Example.com ").row

    assert_equal("lem@example.com", author["email"])
    result = store.create(
      @books,
      "title" => "Solaris",
      "author" => author.key,
      "rating" => "5",
      "formats" => ["Paperback", "", "E-book"],
      "price" => "7,5"
    )

    assert_predicate(result, :ok?)
    row = store.find(@books, result.row.key)

    assert_equal(5, row["rating"])
    assert_equal(%w[Paperback E-book], row["formats"])
    assert_equal(BigDecimal("7.5"), row["price"])
    bad = store.create(@books, "title" => "Bad", "rating" => "6", "formats" => ["Vinyl"])

    assert_equal("must be from 1 to 5", bad.errors["rating"])
    assert_equal("has an option that is not in the list", bad.errors["formats"])
    assert_equal("must be an email address", store.create(@authors, "name" => "X", "email" => "nope").errors["email"])
    assert_equal(
      [row.key],
      store
        .list(@books, filters: [{"field_id" => field(@books, "formats").id, "op" => "contains", "value" => "e-book"}])
        .rows
        .map(&:key)
    )
    assert_equal([row.key], store.list(@books, search: "paperback").rows.map(&:key))
    assert_equal([["★★★★★", 1]], store.series(@books, field(@books, "rating"), "count", nil))
    assert_equal(
      {"formats" => [nil, "[\"Paperback\",\"E-book\"]"]},
      Activity.for_record(@books, row.key).first.diff.slice("formats")
    )
  end
end
