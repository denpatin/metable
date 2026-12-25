require "test_helper"

class ActivityFlowTest < ActionDispatch::IntegrationTest
  setup do
    @authors, @books = build_library
    @data = seed_library(Store::Eav.new, @authors, @books)
    sign_in_as users(:manager)
  end

  test "activity page shows who did what with filters" do
    patch studio_entity_record_path(@books, @data[:war].key), params: {record: {pages: "1300"}}
    get studio_activities_path

    assert_response :success
    assert_select "p", text: /Manager changed Book #1/
    assert_select "dd", text: /1,225 → 1,300/
    assert_select "svg"
    get studio_activities_path(user_id: users(:admin).id)

    assert_select "p", text: /Manager changed/, count: 0
    get studio_activities_path(act: "update", subject: "record", entity_id: @books.id, period: "day")

    assert_select "p", text: /Manager changed Book #1/
    get studio_activities_path(period: "all", page: 2)

    assert_response :success
  end

  test "record history with undo and restore" do
    patch studio_entity_record_path(@books, @data[:war].key), params: {record: {title: "War & Peace"}}
    get history_studio_entity_record_path(@books, @data[:war].key)

    assert_response :success
    assert_select "dd", text: /War and Peace → War & Peace/
    activity = Activity.for_record(@books, @data[:war].key).recent.first
    post(
      undo_studio_activity_path(activity),
      headers: {"HTTP_REFERER" => history_studio_entity_record_path(@books, @data[:war].key)}
    )

    assert_redirected_to history_studio_entity_record_path(@books, @data[:war].key)
    assert_equal "War and Peace", Store::Eav.new.find(@books, @data[:war].key)["title"]
    delete studio_entity_record_path(@books, @data[:war].key)

    assert_nil Store::Eav.new.find(@books, @data[:war].key)
    get history_studio_entity_record_path(@books, @data[:war].key)

    assert_select "span.badge", text: "deleted"
    destroyed = Activity.for_record(@books, @data[:war].key).recent.first
    post undo_studio_activity_path(destroyed)

    assert_equal "War and Peace", Store::Eav.new.find(@books, @data[:war].key)["title"]
    post undo_studio_activity_path(destroyed)
    follow_redirect!

    assert_select "p", text: /already exists/
  end

  test "users cannot open activity" do
    sign_in_as users(:member)
    get studio_activities_path

    assert_redirected_to app_root_path
  end

  test "csv export" do
    get studio_entity_records_path(@books, format: :csv)

    assert_response :success
    assert_equal "text/csv", response.media_type
    lines = response.body.lines

    assert_match(/#,Title,Author,Pages/, lines.first)
    assert_includes response.body, "War and Peace,Tolstoy,1225"
  end

  test "database page offers backups and shows switches" do
    get backup_studio_database_path

    assert_response :success
    assert_equal 2, response.parsed_body["entities"].size
    perform_enqueued_jobs { post materialize_studio_database_path }
    perform_enqueued_jobs { post revert_studio_database_path }
    get studio_database_path

    assert_select "li", text: /Manager moved data into real tables/
    assert_select "li", text: /Manager moved data back into flexible storage/
    assert_equal 2, Backup.dir.glob("*.json").size
  end
end
