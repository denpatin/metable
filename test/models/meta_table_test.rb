require "test_helper"

class MetaTableTest < ActiveSupport::TestCase
  test "derives an identifier from the label" do
    assert_equal "book", MetaTable.create!(label: "Book").name
    assert_equal "kniga", MetaTable.create!(label: "Книга").name
    assert_equal "loan_item", MetaTable.create!(label: "Loan item!").name
  end

  test "suffixes duplicate identifiers" do
    MetaTable.create!(label: "Book")

    assert_equal "book_2", MetaTable.create!(label: "Book").name
  end

  test "falls back when the label has no letters" do
    assert_equal "entity", MetaTable.create!(label: "123").name
  end

  test "keys are sequential per entity" do
    table = MetaTable.create!(label: "Book")

    assert_equal([1, 2, 3], Array.new(3) { table.sequential_key! })
    assert_equal 4, table.reload.next_key
  end

  test "destroying an entity removes fields that link to it" do
    authors, books = build_library
    authors.destroy!

    assert_nil field(books.reload, "author")
    assert_equal 0, MetaRelation.count
  end
end
