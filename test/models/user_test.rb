require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "requires a name" do
    user = User.new(email_address: "new@example.com", password: "password123")

    assert_not user.valid?
    assert user.errors.of_kind?(:name, :blank)
  end
end
