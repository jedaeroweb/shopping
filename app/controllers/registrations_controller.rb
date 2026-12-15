class RegistrationsController < ApplicationController
  allow_unauthenticated_access only: %i[new create]
  before_action :redirect_if_authenticated, only: %i[new create]
  rate_limit to: 10, within: 3.minutes, only: :create,
    with: -> { redirect_to new_registration_path, alert: t("common.rate_limited") }

  def new
    @user = User.new
  end

  def create
    @user = User.new(params.expect(user: %i[name email_address password password_confirmation]))

    if @user.save
      start_new_session_for @user
      redirect_to after_authentication_url, notice: t(".welcome")
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    @user = Current.user
  end

  def update
    @user = Current.user

    if @user.update(update_params)
      # 비밀번호가 바뀌면 다른 기기는 모두 로그아웃시킨다
      @user.sessions.where.not(id: Current.session.id).destroy_all if @user.password_digest_previously_changed?
      redirect_to edit_registration_path, notice: t(".updated"), status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    user = Current.user
    terminate_session
    user.destroy!
    redirect_to root_path, notice: t(".deleted"), status: :see_other
  end

  private
    # password_challenge가 nil이면 현재 비밀번호 검사를 건너뛰므로 항상 값을 채운다
    def update_params
      params.expect(user: %i[name email_address password password_confirmation password_challenge])
            .with_defaults(password_challenge: "")
    end
end
