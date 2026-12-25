require "test_helper"

class MetaFieldTest < ActiveSupport::TestCase
  setup { @table = MetaTable.create!(label: "Book") }

  test "reserved names get a suffix" do
    assert_equal "id_2", MetaField.create!(meta_table: @table, label: "Id", field_type: "text").name
  end

  test "reference requires a target" do
    field = MetaField.new(meta_table: @table, label: "Author", field_type: "reference")

    assert_not field.valid?
    assert_predicate field.errors[:target_table_id], :any?
  end

  test "reference creates a relation and column name" do
    authors = MetaTable.create!(label: "Author")
    field = MetaField.create!(meta_table: @table, label: "Author", field_type: "reference", target_table_id: authors.id)

    assert_equal "author_id", field.column_name
    assert_equal authors, field.relation.target_table
    assert_equal @table, field.relation.source_table
  end

  test "relation target is immutable" do
    authors = MetaTable.create!(label: "Author")
    other = MetaTable.create!(label: "Publisher")
    field = MetaField.create!(meta_table: @table, label: "Author", field_type: "reference", target_table_id: authors.id)
    field.relation.target_table = other

    assert_not field.relation.valid?
  end

  test "choices round trip through text" do
    field = MetaField.create!(
      meta_table: @table,
      label: "Genre",
      field_type: "choice",
      choices_text: "Novel\nPoetry\n\n"
    )

    assert_equal %w[Novel Poetry], field.reload.choices
  end

  test "positions increase" do
    a = MetaField.create!(meta_table: @table, label: "A", field_type: "text")
    b = MetaField.create!(meta_table: @table, label: "B", field_type: "text")

    assert_equal [a, b], @table.fields.to_a
  end
end

class MetaFieldOptionsTest < ActiveSupport::TestCase
  setup { @table = MetaTable.create!(label: "Client") }

  test "form params from the same form keep formula, choices and currency apart" do
    budget = MetaField.create!(
      meta_table: @table,
      label: "Budget",
      field_type: "money",
      choices_text: "",
      currency: "EUR"
    )
    hours = MetaField.create!(
      meta_table: @table,
      label: "Hours",
      field_type: "integer",
      choices_text: "",
      currency: "USD"
    )
    kind = MetaField.create!(
      meta_table: @table,
      label: "Kind",
      field_type: "choice",
      choices_text: "A\nB",
      currency: "USD"
    )
    rate = @table
      .fields
      .build(
        label: "Rate",
        field_type: "computed",
        choices_text: "",
        currency: "USD",
        target_table_id: "",
        formula_left: budget.id.to_s,
        formula_op: "/",
        formula_right: hours.id.to_s,
        formula_constant: "",
        required: "0"
      )

    assert rate.save
    assert_equal "EUR", budget.reload.currency
    assert_equal %w[A B], kind.reload.choices
    assert_equal "Budget divided by Hours", rate.reload.formula_text
    assert_equal BigDecimal("12.5"), rate.compute("budget" => BigDecimal("100"), "hours" => 8)
  end

  test "preloaded reference targets need no more queries" do
    build_library
    tables = MetaTable.includes(fields: {relation: :target_table}).to_a

    assert_equal(0, queries { tables.flat_map(&:reference_fields).each(&:target_table) })
  end
end
