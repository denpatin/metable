class SetupsController < ApplicationController
  allow_unauthenticated_access
  before_action :require_fresh_install
  layout "bare"

  def new
    @user = User.new
    @site = site_defaults
  end

  def create
    @user = User.new(user_params.merge(role: "admin", locale: nil))
    @site = site_defaults.merge(site_params.slice(:name, :locale, :time_zone, :currency))
    if @user.save
      Site.update(**site_params)
      start_new_session_for(@user)
      redirect_to(studio_root_path, notice: I18n.t("setup.welcome", name: @user.name, locale: Site.locale))
    else
      render(:new, status: :unprocessable_entity)
    end
  end

  private

  def require_fresh_install
    redirect_to(root_path) if User.exists?
  end

  def current_locale
    requested = params[:locale].presence || params.dig(:site, :locale)
    Site.locale?(requested) ? requested.to_s : browser_locale
  end

  def browser_locale
    request.env["HTTP_ACCEPT_LANGUAGE"].to_s.scan(/[a-zA-Z]{2}(?:-[a-zA-Z]{2})?/).each do |tag|
      code = Site::LOCALES.keys.find { |l| l.casecmp?(tag) || l.split("-").first.casecmp?(tag.split("-").first) }
      return code if code
    end

    Site.locale
  end

  def site_defaults
    locale = I18n.locale.to_s
    defaults = Site::LOCALES.fetch(locale)
    {name: "", locale: locale, time_zone: defaults[:time_zone], currency: defaults[:currency]}
  end

  def user_params = params.expect(user: %i[name email_address password])

  def site_params = params.fetch(:site, {}).permit(:name, :logo, :locale, :time_zone, :currency).to_h.symbolize_keys
end
