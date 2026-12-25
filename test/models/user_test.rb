require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")

    assert_equal("downcased@example.com", user.email_address)
  end

  test "roles form a hierarchy" do
    assert_predicate users(:admin), :manager_or_above?
    assert_predicate users(:manager), :manager_or_above?
    assert_not users(:member).manager_or_above?
  end
end
