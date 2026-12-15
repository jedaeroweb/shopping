require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "signs up and signs in, ignoring the admin flag" do
    get new_registration_url
    assert_response :success

    assert_difference("User.count", 1) do
      post registration_url, params: { user: {
        name: "김철수", email_address: " New@Example.com ", password: "password123",
        password_confirmation: "password123", admin: true
      } }
    end
    assert_redirected_to root_url
    assert_not User.find_by!(email_address: "new@example.com").admin?

    follow_redirect!
    assert_select ".site-header", /김철수님/
  end

  test "rejects invalid sign ups" do
    assert_no_difference("User.count") do
      post registration_url, params: { user: { email_address: users(:one).email_address, password: "short" } }
    end

    assert_response :unprocessable_content
    assert_select "#error_explanation li", 3
  end

  test "requires sign in to edit" do
    get edit_registration_url
    assert_redirected_to new_session_url
  end

  test "updating requires the current password" do
    sign_in_as users(:one)
    get edit_registration_url
    assert_response :success

    [ {}, { password_challenge: "wrong" } ].each do |challenge|
      patch registration_url, params: { user: { name: "변경" }.merge(challenge) }
      assert_response :unprocessable_content
    end
    assert_equal "홍길동", User.find(users(:one).id).name

    patch registration_url, params: { user: {
      name: "홍길순", password: "", password_confirmation: "", password_challenge: "password123"
    } }
    assert_redirected_to edit_registration_url
    user = User.find(users(:one).id)
    assert_equal "홍길순", user.name
    assert user.authenticate("password123")
  end

  test "changing the password signs out other devices" do
    other = users(:one).sessions.create!
    sign_in_as users(:one)

    patch registration_url, params: { user: {
      password: "newpassword", password_confirmation: "newpassword", password_challenge: "password123"
    } }

    assert_not Session.exists?(other.id)
    get edit_registration_url
    assert_response :success
  end

  test "deletes the account" do
    sign_in_as users(:one)

    assert_difference("User.count", -1) { delete registration_url }
    assert_redirected_to root_url
    get cart_url
    assert_redirected_to new_session_url
  end
end
