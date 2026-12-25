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
end
