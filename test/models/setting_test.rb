require "test_helper"

class SettingTest < ActiveSupport::TestCase
  test "values are read once per request and written through" do
    Setting.set("site_name", "Metable")

    assert_equal "Metable", Setting.get("site_name")
    assert_equal(0, queries { 3.times { Setting.get("site_name") } })
    Setting.set("site_name", "Team")

    assert_equal "Team", Setting.get("site_name")
    Setting.find_by!(name: "site_name").update!(value: "Elsewhere")

    assert_equal "Team", Setting.get("site_name")
    Current.settings = nil

    assert_equal "Elsewhere", Setting.get("site_name")
  end
end
