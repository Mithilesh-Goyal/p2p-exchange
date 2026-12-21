# Remembers the visitor's language (English or Hindi) and sends them back where they were.
class LocalesController < ApplicationController
  skip_before_action :authenticate_user!

  def update
    locale = params[:locale].to_s
    if I18n.available_locales.map(&:to_s).include?(locale)
      cookies.permanent[:locale] = { value: locale, same_site: :lax }
    end
    redirect_back_or_to root_path
  end
end
