require "test_helper"

require_relative "store_behavior"

class StoreSqlTest < ActiveSupport::TestCase
  include StoreBehavior

  setup do
    @authors, @books = build_library
    Materializer::Apply.new.call
  end

  teardown do
    Materializer::Revert.new.call if DataMode.materialized?
  end

  def store = (@store ||= Store::Sql.new)

  test "current store follows the mode" do
    assert_kind_of Store::Sql, Store.current
    Materializer::Revert.new.call

    assert_kind_of Store::Eav, Store.current
  end
end
