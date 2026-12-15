class Admin::BaseController < ApplicationController
  layout "admin"

  before_action :require_admin

  private
    # 관리자 화면은 한국어로만 제공한다
    def current_locale
      :ko
    end

    def require_admin
      redirect_to root_path, alert: "관리자만 접근할 수 있습니다." unless Current.user.admin?
    end
end
