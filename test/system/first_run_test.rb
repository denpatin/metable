require "application_system_test_case"

class FirstRunTest < ApplicationSystemTestCase
  test "a fresh install creates the administrator and lands in the studio" do
    User.delete_all
    visit root_path
    assert_current_path new_setup_path
    fill_in "user[name]", with: "Ada"
    fill_in "user[email_address]", with: "ada@example.com"
    fill_in "user[password]", with: "longenough"
    click_button "Create workspace"
    assert_current_path studio_root_path
    assert_selector "header", text: "Ada"
    assert_selector "a", text: "People"
  end
end
