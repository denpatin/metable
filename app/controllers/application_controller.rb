class ApplicationController < ActionController::Base
  include Authentication

  allow_browser versions: :modern
  stale_when_importmap_changes
  around_action :localize
  helper_method :store, :in_project?

  private

  def store = Store.current

  def in_project? = Tenant.selected&.project?

  def localize(&)
    I18n.with_locale(current_locale) { Time.use_zone(Site.time_zone, &) }
  end

  def current_locale
    requested = params[:locale].to_s
    return requested if Site.locale?(requested)

    resume_session
    Current.user&.locale.presence || Site.locale
  end

  def require_manager!
    redirect_to(app_root_path, alert: t("flash.managers_only")) unless Current.user.manager_or_above?
  end
end
