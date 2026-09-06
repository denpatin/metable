require "test_helper"

class ActivityTest < ActiveSupport::TestCase
  test "catalog changes are audited with the acting user" do
    Current.session = users(:manager).sessions.create!
    table = MetaTable.create!(label: "Book")
    field = MetaField.create!(meta_table: table, label: "Title", field_type: "text")
    table.update!(label: "Volume", next_key: 9)
    field.update!(label: "Name", position: 4)
    page = Page.create!(title: "Catalog")
    widget = page.widgets.create!(kind: "text", x: 0, y: 0, w: 3, h: 3, settings: {"body" => "Hi"})
    widget.update!(x: 5)
    widget.update!(settings: {"body" => "Hello"})
    field.destroy!
    table.destroy!
    log = Activity.recent.to_a.reverse
    assert_equal [users(:manager).id], log.map(&:user_id).uniq
    assert_equal(
      [
        %w[create entity],
        %w[create parameter],
        %w[update entity],
        %w[update parameter],
        %w[create page],
        %w[create widget],
        %w[update widget],
        %w[destroy parameter],
        %w[destroy entity]
      ],
      log.map { |a| [a.action, a.subject] }
    )
    assert_equal({"label" => ["Book", "Volume"]}, log[2].diff)
    assert_equal({"label" => ["Title", "Name"]}, log[3].diff)
    assert_equal "Book", log[0].label
    assert_nil log.last.meta_table_id
    assert_equal "Volume", log.last.label
    assert_equal "Text · Catalog", log[5].label
  ensure
    Current.session = nil
  end

  test "periods and undoability" do
    table = MetaTable.create!(label: "Book")
    MetaField.create!(meta_table: table, label: "Title", field_type: "text")
    row = Store::Eav.new.create(table.reload, "title" => "A").row
    Store::Eav.new.destroy(table, row.key)
    assert_equal 2, Activity.where(subject: "record").count
    assert Activity.where(subject: "record", action: "destroy").first.undoable?
    assert_not Activity.where(subject: "record", action: "create").first.undoable?
    assert_equal Activity.count, Activity.in_period("day").count
    Activity.update_all(created_at: 10.days.ago)
    assert_equal 0, Activity.in_period("week").count
    assert_equal Activity.count, Activity.in_period("month").count
  end
end
