class LocalesController < ApplicationController
  allow_unauthenticated_access

  def update
    if code = supported_locale(params[:code])
      cookies.permanent[:locale] = { value: code, same_site: :lax }
    end

    redirect_back_or_to root_path, allow_other_host: false, status: :see_other
  end
end
