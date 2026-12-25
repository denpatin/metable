require "test_helper"

class SwitchIntegrityTest < ActiveSupport::TestCase
  setup do
    @things = MetaTable.create!(label: "Door")
    MetaField.create!(meta_table: @things, label: "Code", field_type: "secret")
    MetaField.create!(meta_table: @things, label: "Opens", field_type: "time")
    @things.reload
  end

  test "secrets and times survive both directions" do
    key = Store.current.create(@things, "code" => "4711", "opens" => "10:30").row.key
    Materializer::Apply.new.call

    assert_equal %w[4711 10:30], Store.current.find(@things, key).values.values_at("code", "opens")
    Materializer::Revert.new.call

    assert_equal %w[4711 10:30], Store.current.find(@things, key).values.values_at("code", "opens")
  end

  test "a time of day does not depend on the time zone" do
    key = Store.current.create(@things, "opens" => "10:30").row.key
    Materializer::Apply.new.call

    Time.use_zone("Europe/Moscow") { assert_equal "10:30", Store.current.find(@things, key)["opens"] }
  end

  test "keys of deleted records are never reused" do
    first = Store.current.create(@things, "code" => "a").row.key
    second = Store.current.create(@things, "code" => "b").row.key
    Store.current.destroy(@things, second)
    Materializer::Apply.new.call

    third = Store.current.create(@things, "code" => "c").row.key

    assert_equal second + 1, third
    Store.current.destroy(@things, third)
    Store.current.destroy(@things, first)
    Store.current.restore(@things, first, "code" => "a")
    Materializer::Revert.new.call

    assert_equal third + 1, Store.current.create(@things.reload, "code" => "d").row.key
  end

  test "a value that cannot be converted stops the switch instead of being dropped" do
    count = MetaField.create!(meta_table: @things, label: "Count", field_type: "integer")
    key = Store.current.create(@things.reload, "count" => "3").row.key
    MetaValue.find_by!(meta_field_id: count.id).update!(value: "many", number: nil)
    clean = Struct.new(:nulls) { def blocking? = false }.new(Set.new)

    Materializer::Preflight.stub(:new, -> { Struct.new(:run).new(clean) }) do
      assert_raises(Materializer::Error) { Materializer::Apply.new.call }
    end

    Store.reset!

    assert_equal "many", Store.current.find(@things, key)["count"]
  end

  test "the planner knows the size of moved tables at once" do
    3.times { Store.current.create(@things, "code" => "a") }
    Materializer::Apply.new.call

    assert_equal 3, estimated_rows("mt_door")
    Materializer::Revert.new.call

    assert_equal [3, 3], [estimated_rows("meta_records"), estimated_rows("meta_values")]
  end

  def estimated_rows(table)
    connection.select_value("SELECT reltuples::int FROM pg_class WHERE oid = '#{table}'::regclass")
  end
end
