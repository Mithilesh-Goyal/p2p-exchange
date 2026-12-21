class ApplicationController < ActionController::Base
  include Pundit::Authorization

  allow_browser versions: :modern
  around_action :use_locale
  before_action :authenticate_user!

  rescue_from Pundit::NotAuthorizedError do
    redirect_to root_path, alert: t("flash.not_allowed")
  end

  private

  # Language order: the visitor's saved choice, then their browser's language, then English.
  def use_locale(&)
    I18n.with_locale(requested_locale, &)
  end

  def requested_locale
    saved = cookies[:locale].to_s
    return saved.to_sym if I18n.available_locales.map(&:to_s).include?(saved)

    request.headers["Accept-Language"].to_s.match?(/\Ahi\b/i) ? :hi : I18n.default_locale
  end
end
