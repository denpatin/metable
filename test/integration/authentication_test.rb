require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  test "anonymous visitors are sent to sign in" do
    get studio_root_path
    assert_redirected_to new_session_path
  end

  test "root redirects by role" do
    sign_in_as users(:member)
    get root_path
    assert_redirected_to app_root_path
    sign_in_as users(:manager)
    get root_path
    assert_redirected_to studio_root_path
  end

  test "users cannot open studio" do
    sign_in_as users(:member)
    get studio_entities_path
    assert_redirected_to app_root_path
    get studio_users_path
    assert_redirected_to app_root_path
  end

  test "a fresh install asks for the first administrator" do
    User.delete_all
    get studio_root_path
    assert_redirected_to new_setup_path
    get new_setup_path
    assert_response :success
    post setup_path, params: {user: {name: "Ada", email_address: "ada@example.com", password: "short"}}
    assert_response :unprocessable_entity
    post setup_path, params: {user: {name: "Ada", email_address: "ada@example.com", password: "longenough"}}
    assert_redirected_to studio_root_path
    assert User.find_by!(email_address: "ada@example.com").admin?
    get new_setup_path
    assert_redirected_to root_path
    post setup_path, params: {user: {name: "Eve", email_address: "eve@example.com", password: "longenough"}}
    assert_redirected_to root_path
    assert_equal 1, User.count
  end
end
