require "test_helper"

class SwitchTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  setup do
    @authors, @books = build_library
    @data = seed_library(Store::Eav.new, @authors, @books)
  end

  test "a switch runs in the background, reports progress and signs the log" do
    switch = nil
    assert_enqueued_with(job: SwitchJob) { switch = Switch.start("apply", user: users(:manager)) }
    assert_predicate switch, :active?
    assert_nil Switch.start("revert", user: users(:manager))
    perform_enqueued_jobs

    assert_equal ["done", 100], switch.reload.values_at(:status, :progress)
    Current.data_state = nil

    assert_predicate DataMode, :materialized?
    assert_equal users(:manager), Activity.where(subject: "database").recent.first.user
  end

  test "records are refused while data is moving and accepted afterwards" do
    switch = Switch.start("apply", user: users(:manager))
    result = Store.current.create(@books, "title" => "Now")

    assert_match(/being moved/, result.errors["base"])
    assert_not Store.current.destroy(@books, @data[:war].key)
    switch.update_columns(updated_at: 5.minutes.ago)

    assert_predicate Store.current.create(@books, "title" => "Later"), :ok?
  end

  test "a failed switch keeps the data and explains why" do
    MetaValue.find_by(meta_field_id: field(@books, "pages").id).update!(value: "many", number: nil)
    switch = Switch.start("apply", user: users(:manager))
    perform_enqueued_jobs

    assert_predicate switch.reload, :failed?
    assert_predicate switch.message, :present?
    assert_not DataMode.materialized?
    assert_equal 2, Store::Eav.new.count(@books)
  end

  test "an unexpected error fails the switch and lets people write again" do
    switch = Switch.start("apply", user: users(:manager))
    Backup.stub(:write!, -> (*) { raise Errno::ENOSPC }) { perform_enqueued_jobs }

    assert_predicate switch.reload, :failed?
    assert_predicate Store.current.create(@books, "title" => "Later"), :ok?
  end

  test "a switch without a heartbeat is marked as interrupted" do
    switch = Switch.start("apply", user: users(:manager))
    switch.update_columns(updated_at: 5.minutes.ago)

    assert_equal "interrupted", Switch.latest.status
  end
end
