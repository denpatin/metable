require "test_helper"

class DataModeTest < ActiveSupport::TestCase
  setup do
    @authors, @books = build_library
    @data = seed_library(Store::Eav.new, @authors, @books)
  end

  teardown do
    Materializer::Revert.new.call if DataMode.materialized?
  end

  test "a write that began before a switch lands in the storage now in use" do
    stale = Store::Eav.new
    Materializer::Apply.new.call
    created = stale.create(@books, "title" => "Late")

    assert_predicate created, :ok?
    assert_predicate stale.update(@books, @data[:war].key, "pages" => "1300"), :ok?
    assert stale.destroy(@books, @data[:onegin].key)
    assert_equal 0, MetaRecord.count
    sql = Store::Sql.new

    assert_equal(
      ["Late", 1300],
      [sql.find(@books, created.row.key)["title"], sql.find(@books, @data[:war].key)["pages"]]
    )
    assert_nil sql.find(@books, @data[:onegin].key)
  end

  test "a switch starts only from the opposite mode" do
    assert_raises(DataMode::Conflict) { Materializer::Revert.new.call }
    Materializer::Apply.new.call
    assert_raises(DataMode::Conflict) { Materializer::Apply.new.call }
    assert_predicate DataMode, :materialized?
  end

  test "a failed log entry takes the record change back" do
    Activity.stub(:log!, -> (*, **) { raise ActiveRecord::StatementInvalid, "disk full" }) do
      assert_raises(ActiveRecord::StatementInvalid) { Store::Eav.new.create(@books, "title" => "Lost") }
    end

    assert_equal 2, Store::Eav.new.count(@books)
  end
end
