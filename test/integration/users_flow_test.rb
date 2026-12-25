require "test_helper"

class UsersFlowTest < ActionDispatch::IntegrationTest
  test "admins manage everyone and every role" do
    sign_in_as users(:admin)
    get studio_users_path

    assert_response :success
    assert_select "td", text: "manager@example.com"
    assert_select "td", text: "user@example.com"
    post(
      studio_users_path,
      params: {user: {name: "Nina", email_address: "nina@example.com", password: "secret123", role: "manager"}}
    )
    nina = User.find_by!(email_address: "nina@example.com")

    assert_predicate nina, :manager?
    assert_equal users(:admin), nina.created_by
    patch(
      studio_user_path(nina),
      params: {user: {name: "Nina", email_address: nina.email_address, password: "", role: "admin"}}
    )

    assert_predicate nina.reload, :admin?
    assert nina.authenticate("secret123")
    delete studio_user_path(nina)

    assert_nil User.find_by(email_address: "nina@example.com")
  end

  test "managers see and manage only the users they invited" do
    sign_in_as users(:manager)
    get studio_users_path

    assert_select "td", text: "user@example.com"
    assert_select "td", text: "admin@example.com", count: 0
    assert_select "select[name='user[role]']", count: 0
    post(
      studio_users_path,
      params: {user: {name: "Nina", email_address: "nina@example.com", password: "secret123", role: "admin"}}
    )
    nina = User.find_by!(email_address: "nina@example.com")

    assert_predicate nina, :user?
    assert_equal users(:manager), nina.created_by
    patch(
      studio_user_path(nina),
      params: {user: {name: "Nina", email_address: nina.email_address, password: "", role: "manager"}}
    )

    assert_predicate nina.reload, :user?
    get edit_studio_user_path(users(:admin))

    assert_response :not_found
    patch(
      studio_user_path(users(:admin)),
      params: {user: {name: "Owned", email_address: "admin@example.com", role: "user"}}
    )

    assert_response :not_found
    assert_predicate users(:admin).reload, :admin?
    delete studio_user_path(users(:admin))

    assert_response :not_found
    assert User.exists?(users(:admin).id)
    stranger = User.create!(
      name: "Stranger",
      email_address: "stranger@example.com",
      password: "secret123",
      role: "user",
      created_by: users(:admin)
    )
    get edit_studio_user_path(stranger)

    assert_response :not_found
  end

  test "nobody edits or deletes themselves" do
    sign_in_as users(:admin)
    patch(
      studio_user_path(users(:admin)),
      params: {user: {name: "Admin", email_address: "admin@example.com", role: "user"}}
    )

    assert_response :not_found
    delete studio_user_path(users(:admin))

    assert_response :not_found
    assert User.exists?(users(:admin).id)
  end

  test "rejects invalid people" do
    sign_in_as users(:admin)
    post studio_users_path, params: {user: {name: "", email_address: "bad", password: "x", role: "user"}}

    assert_response :unprocessable_entity
  end
end
