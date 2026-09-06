require "test_helper"

class FieldTypeTest < ActiveSupport::TestCase
  test "casts by type" do
    assert_equal 12, FieldType.cast("integer", " 12 ")
    assert_equal BigDecimal("12.5"), FieldType.cast("decimal", "12,5")
    assert_equal BigDecimal("99.9"), FieldType.cast("money", "99.9")
    assert_equal true, FieldType.cast("boolean", "1")
    assert_equal false, FieldType.cast("boolean", "false")
    assert_equal Date.new(2026, 1, 2), FieldType.cast("date", "2026-01-02")
    assert_equal Time.utc(2026, 1, 2, 10, 0, 0), FieldType.cast("datetime", "2026-01-02T10:00:00Z")
    assert_equal "09:05", FieldType.cast("time", "09:05:33")
    assert_equal "ada@example.com", FieldType.cast("email", " Ada@Example.com ")
    assert_equal "+886 912 345 678", FieldType.cast("phone", "+886 912 345 678")
    assert_equal "https://example.com/a", FieldType.cast("url", "https://example.com/a")
    assert_equal 4, FieldType.cast("rating", "4")
    assert_equal %w[A B], FieldType.cast("multi_choice", ["A", "", "B", "A"])
    assert_equal %w[A B], FieldType.cast("multi_choice", "[\"A\",\"B\"]")
    assert_equal %w[A B], FieldType.cast("multi_choice", "A; B")
    assert_equal "#ff0000", FieldType.cast("color", " #FF0000 ")
    assert_nil FieldType.cast("integer", " ")
    assert_nil FieldType.cast("multi_choice", [""])
  end

  test "rejects invalid input" do
    assert_raises(FieldType::CastError) { FieldType.cast("integer", "12.5") }
    assert_raises(FieldType::CastError) { FieldType.cast("date", "yesterday") }
    assert_raises(FieldType::CastError) { FieldType.cast("boolean", "maybe") }
    assert_raises(FieldType::CastError) { FieldType.cast("email", "nope") }
    assert_raises(FieldType::CastError) { FieldType.cast("phone", "call me") }
    assert_raises(FieldType::CastError) { FieldType.cast("url", "example.com") }
    assert_raises(FieldType::CastError) { FieldType.cast("rating", "0") }
    assert_raises(FieldType::CastError) { FieldType.cast("time", "25:00") }
    assert_raises(FieldType::CastError) { FieldType.cast("color", "red") }
  end

  test "serialize and cast are inverse" do
    %w[integer decimal money boolean date datetime time text email multi_choice]
      .zip(
        [
          5,
          BigDecimal("1.25"),
          BigDecimal("19.99"),
          false,
          Date.new(2026, 5, 6),
          Time.utc(2026, 5, 6, 7, 8, 9),
          "07:08",
          "x",
          "a@b.co",
          %w[A B]
        ]
      )
      .each { |type, value| assert_equal value, FieldType.cast(type, FieldType.serialize(type, value)) }
  end

  test "files are lists of uploaded entries" do
    blob = ActiveStorage::Blob.create_and_upload!(
      io: StringIO.new("%PDF-1.4"),
      filename: "scan.pdf",
      content_type: "application/pdf"
    )
    entry = {"id" => blob.id, "name" => "scan.pdf", "type" => "application/pdf", "size" => 8}
    assert_equal [entry], FieldType.cast("files", ["", blob.id.to_s])
    assert_equal [entry], FieldType.cast("files", FieldType.serialize("files", [entry]))
    assert_equal [entry], FieldType.load("files", FieldType.dump("files", [entry]))
    assert_nil FieldType.cast("files", ["", "0", "999999"])
    assert_equal "scan.pdf", FieldType.display("files", [entry])
    assert_raises(FieldType::CastError) { FieldType.cast("files", "[oops") }
  end

  test "displays for people" do
    assert_equal "$1,234.50", FieldType.display("money", BigDecimal("1234.5"), currency: "USD")
    assert_equal "€3.00", FieldType.display("money", BigDecimal("3"), currency: "EUR")
    assert_equal "12.5%", FieldType.display("percent", BigDecimal("12.5"))
    assert_equal "★★★☆☆", FieldType.display("rating", 3)
    assert_equal "••••••", FieldType.display("secret", "hunter2")
    assert_equal "A, B", FieldType.display("multi_choice", %w[A B])
    assert_equal "Yes", FieldType.display("boolean", true)
  end

  test "every stored type has a column and every type has a group" do
    FieldType::STORED.each { |type| assert FieldType.column(type) }
    assert_equal FieldType::TYPES.sort, FieldType::GROUPS.values.flatten.sort
  end
end
