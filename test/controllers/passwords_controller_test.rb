require "test_helper"

class PasswordsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = User.take }

  test "new" do
    get new_password_path
    assert_response :success
  end

  test "create" do
    post passwords_path, params: { email_address: @user.email_address }
    assert_enqueued_email_with PasswordsMailer, :reset, args: [ @user ]
    assert_redirected_to new_session_path

    follow_redirect!
    assert_notice "재설정 안내를 보냈습니다"
  end

  test "create for an unknown user redirects but sends no mail" do
    post passwords_path, params: { email_address: "missing-user@example.com" }
    assert_enqueued_emails 0
    assert_redirected_to new_session_path

    follow_redirect!
    assert_notice "재설정 안내를 보냈습니다"
  end

  test "edit" do
    get edit_password_path(@user.password_reset_token)
    assert_response :success
  end

  test "edit with invalid password reset token" do
    get edit_password_path("invalid token")
    assert_redirected_to new_password_path

    follow_redirect!
    assert_notice "만료되었습니다"
  end

  test "update" do
    assert_changes -> { @user.reload.password_digest } do
      put password_path(@user.password_reset_token), params: { password: "newpassword", password_confirmation: "newpassword" }
      assert_redirected_to new_session_path
    end

    follow_redirect!
    assert_notice "비밀번호를 변경했습니다"
  end

  test "update with non matching passwords" do
    token = @user.password_reset_token
    assert_no_changes -> { @user.reload.password_digest } do
      put password_path(token), params: { password: "newpassword", password_confirmation: "different" }
      assert_redirected_to edit_password_path(token)
    end

    follow_redirect!
    assert_notice "일치해야 합니다"
  end

  test "update with a blank password is rejected" do
    token = @user.password_reset_token
    put password_path(token), params: { password: "", password_confirmation: "" }

    assert_redirected_to edit_password_path(token)
  end

  private
    def assert_notice(text)
      assert_select ".flash", /#{text}/
    end
end
