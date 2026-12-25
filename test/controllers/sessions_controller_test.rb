require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = users(:member) }

  test "new" do
    get new_session_path

    assert_response :success
  end

  test "create with valid credentials" do
    post session_path, params: {email_address: @user.email_address, password: "password"}

    assert_redirected_to root_path
    assert_match(/#{cookie}=.+httponly; samesite=lax/i, Array(response.headers["set-cookie"]).join)
  end

  test "create with invalid credentials" do
    post session_path, params: {email_address: @user.email_address, password: "wrong"}

    assert_redirected_to new_session_path
    assert_no_match(/#{cookie}/, Array(response.headers["set-cookie"]).join)
  end

  test "destroy" do
    sign_in_as @user
    delete session_path

    assert_redirected_to new_session_path
    get studio_root_path

    assert_redirected_to new_session_path
    assert_equal 0, @user.sessions.count
  end
end
