require "test_helper"

class MaterializerTest < ActiveSupport::TestCase
  setup do
    @authors, @books = build_library
    @data = seed_library(Store::Eav.new, @authors, @books)
  end

  teardown do
    Materializer::Revert.new.call if DataMode.materialized?
  end

  test "apply builds real tables and moves the data" do
    Materializer::Apply.new.call
    assert DataMode.materialized?
    assert connection.table_exists?("mt_book")
    assert_equal(
      %w[id title author_id pages price available genre added_at notes rating formats created_at updated_at],
      connection.columns("mt_book").map(&:name)
    )
    assert_equal :decimal, connection.columns("mt_book").find { |c| c.name == "price" }.type
    assert_equal :text, connection.columns("mt_book").find { |c| c.name == "formats" }.type
    assert connection.column_exists?("mt_author", "email")
    assert connection.foreign_key_exists?("mt_book", column: "author_id")
    assert connection.index_exists?("mt_book", "author_id")
    assert_equal 0, MetaRecord.count
    assert_equal 0, MetaValue.count
    sql = Store::Sql.new
    war = sql.find(@books, @data[:war].key)
    assert_equal "War and Peace", war["title"]
    assert_equal @data[:tolstoy].key, war["author"]
    assert_equal BigDecimal("19.99"), war["price"]
    assert_equal Time.utc(2026, 1, 2, 10), war["added_at"]
    assert_equal @data[:war].created_at.to_i, war.created_at.to_i
    fresh = sql.create(@books, "title" => "New").row
    assert_equal 3, fresh.key
    assert_equal "apply", Activity.where(subject: "database").recent.first.action
  end

  test "revert restores the flexible store with identical data" do
    before = Store::Eav.new.all(@books).map { |r| [r.key, r.values] }
    Materializer::Apply.new.call
    Store::Sql.new.create(@books, "title" => "Materialized only", "author" => @data[:pushkin].key)
    Materializer::Revert.new.call
    assert_not DataMode.materialized?
    assert_not connection.table_exists?("mt_book")
    assert_not connection.table_exists?("mt_author")
    eav = Store::Eav.new
    after = eav.all(@books).map { |r| [r.key, r.values] }
    assert_equal before, after.reject { |key, _| key == 3 }
    assert_equal "Materialized only", eav.find(@books, 3)["title"]
    assert_equal 4, eav.create(@books, "title" => "Next").row.key
    assert_equal "revert", Activity.where(subject: "database").recent.first.action
  end

  test "round trip twice keeps keys and data" do
    2.times do
      Materializer::Apply.new.call
      Materializer::Revert.new.call
    end

    eav = Store::Eav.new
    assert_equal [2, 1], eav.all(@books).map(&:key)
    assert_equal "Eugene Onegin", eav.find(@books, 2)["title"]
    assert_equal 3, eav.create(@books, "title" => "Third").row.key
  end

  test "large volumes round trip in batches with verification" do
    now = Time.current
    records = (3..1203).map { |key| {meta_table_id: @books.id, key: key, created_at: now, updated_at: now} }
    MetaRecord.insert_all!(records)
    ids = MetaRecord.where(meta_table_id: @books.id).where("key >= 3").pluck(:key, :id)
    title = field(@books, "title")
    pages = field(@books, "pages")
    values = ids.flat_map { |key, id|
      [
        {meta_record_id: id, meta_field_id: title.id, value: "Book #{key}"},
        {meta_record_id: id, meta_field_id: pages.id, value: key.to_s}
      ]
    }
    MetaValue.insert_all!(values)
    @books.bump_key!(1204)
    before = Materializer::Verify
      .new(Store::Eav.new, Store::Eav.new)
      .send(:fingerprint, Store::Eav.new, @books, Set.new)
    Materializer::Apply.new.call
    sql = Store::Sql.new
    assert_equal 1203, sql.count(@books)
    assert_equal "Book 777", sql.find(@books, 777)["title"]
    assert_equal 1203 * 1204 / 2 - 3 + 1225 + 240, sql.aggregate(@books, "sum", pages)
    Materializer::Revert.new.call
    after = Materializer::Verify.new(Store::Eav.new, Store::Eav.new).send(:fingerprint, Store::Eav.new, @books, Set.new)
    assert_equal before, after
    assert_equal 1204, Store::Eav.new.create(@books, "title" => "Next").row.key
  end

  test "verification rolls apply back when copied data differs" do
    broken = Object.new
    broken.define_singleton_method(:call) { |_|
      raise Materializer::Error, "Book: copied data does not match the source"
    }
    Materializer::Verify.stub(:new, -> (*, **) { broken }) do
      error = assert_raises(Materializer::Error) { Materializer::Apply.new.call }
      assert_match "does not match", error.message
    end

    assert_not DataMode.materialized?
    assert_not connection.table_exists?("mt_book")
    assert_equal 2, MetaRecord.where(meta_table: @books).count
  end

  test "backup file is written before switching" do
    dir = Backup::DIR
    before = Dir.glob(dir.join("*.json")).size
    Materializer::Apply.new(backup: true).call
    files = Dir.glob(dir.join("*.json")).sort
    assert_equal before + 1, files.size
    data = JSON.parse(File.read(files.last))
    assert_equal "metable", data["mode"]
    book = data["entities"].find { |e| e["name"] == "book" }
    assert_equal 2, book["rows"].size
    assert_equal "War and Peace", book["rows"].find { |r| r["key"] == 1 }["values"]["title"]
    assert_equal "author", book["fields"].find { |f| f["name"] == "author" }["target"]
    File.delete(files.last)
  end

  test "preflight blocks uncastable values unless forced" do
    MetaValue
      .find_by(meta_field_id: field(@books, "pages").id, meta_record: MetaRecord.find_by(meta_table: @books, key: 1))
      .update!(value: "many")
    error = assert_raises(Materializer::Blocked) { Materializer::Apply.new.call }
    assert_equal 1, error.report.invalid.size
    assert_equal "pages", error.report.invalid.first.field.name
    Materializer::Apply.new(force: true).call
    assert_nil Store::Sql.new.find(@books, 1)["pages"]
  end

  test "dangling links are nulled" do
    MetaRecord.find_by(meta_table: @authors, key: @data[:tolstoy].key).destroy!
    report = Materializer::Apply.new.call
    assert_equal 1, report.dangling.size
    assert_nil Store::Sql.new.find(@books, @data[:war].key)["author"]
  end

  test "computed parameters are not materialized and keep working" do
    pages = field(@books, "pages")
    MetaField.create!(
      meta_table: @books,
      label: "Doubled",
      field_type: "computed",
      formula_left: pages.id,
      formula_op: "*",
      formula_constant: 2
    )
    @books.reload
    Materializer::Apply.new.call
    assert_not connection.column_exists?("mt_book", "doubled")
    assert_equal 2450, Store::Sql.new.find(@books, 1)["doubled"]
    pages.update!(field_type: "computed", formula_left: field(@books, "price").id, formula_op: "+", formula_constant: 1)
    assert_not connection.column_exists?("mt_book", "pages")
    assert_equal BigDecimal("20.99"), Store::Sql.new.find(@books.reload, 1)["pages"]
    pages.update!(field_type: "integer")
    assert connection.column_exists?("mt_book", "pages")
    assert_nil Store::Sql.new.find(@books.reload, 1)["pages"]
    Materializer::Revert.new.call
    assert_nil Store::Eav.new.find(@books, 1)["doubled"]
    Store::Eav.new.update(@books, 1, "pages" => "10")
    assert_equal 20, Store::Eav.new.find(@books, 1)["doubled"]
  end

  test "catalog changes apply live while materialized" do
    Materializer::Apply.new.call
    publishers = MetaTable.create!(label: "Publisher")
    assert connection.table_exists?("mt_publisher")
    model = Store::Sql.model_for(publishers)
    assert_not_includes model.column_names, "name"
    name = MetaField.create!(meta_table: publishers, label: "Name", field_type: "text")
    assert connection.column_exists?("mt_publisher", "name")
    assert_includes Store::Sql.model_for(publishers).column_names, "name"
    assert_not_same model, Store::Sql.model_for(publishers)
    link = MetaField.create!(
      meta_table: @books,
      label: "Publisher",
      field_type: "reference",
      target_table_id: publishers.id
    )
    assert connection.foreign_key_exists?("mt_book", column: "publisher_id")
    name.update!(label: "Title", name: "title")
    assert connection.column_exists?("mt_publisher", "title")
    assert_not connection.column_exists?("mt_publisher", "name")
    field(@books.reload, "pages").update!(field_type: "decimal")
    assert_equal :decimal, connection.columns("mt_book").find { |c| c.name == "pages" }.type
    assert_equal BigDecimal("1225"), Store::Sql.new.find(@books, 1)["pages"]
    link.destroy!
    assert_not connection.column_exists?("mt_book", "publisher_id")
    publishers.update!(label: "Press", name: "press")
    assert connection.table_exists?("mt_press")
    publishers.destroy!
    assert_not connection.table_exists?("mt_press")
    @authors.destroy!
    assert_not connection.table_exists?("mt_author")
    assert_not connection.column_exists?("mt_book", "author_id")
    assert_equal "War and Peace", Store::Sql.new.find(@books.reload, 1)["title"]
    assert_equal "entity", Activity.where(action: "destroy").recent.first.subject
  end
end
