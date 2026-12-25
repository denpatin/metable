class SignupsController < ApplicationController
  allow_unauthenticated_access
  before_action :require_open_signup, only: :create
  rate_limit(
    to: 5,
    within: 1.hour,
    only: :create,
    with: -> { redirect_to(root_path, alert: I18n.t("session.rate_limited")) }
  )
  layout "bare"

  def new
    @signup = Signup.new(site: site_defaults)
  end

  def create
    site = site_defaults.merge(site_params)
    origin = {user_agent: request.user_agent, ip_address: request.remote_ip}
    @signup = Signup.new(**user_params, site: site, origin: origin)
    if @signup.save
      remember(@signup.session, company: @signup.company)
      redirect_to("/#{@signup.company.slug}/")
    else
      render(:new, status: :unprocessable_content)
    end
  end

  def find
    company = Company.ready.find_by(slug: params[:company].to_s.strip.downcase)
    return redirect_to(root_path, alert: t("setup.not_found")) if company.nil?

    redirect_to("/#{company.slug}/")
  end

  private

  def require_open_signup
    redirect_to(root_path, alert: t("setup.closed")) unless Signup.open?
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

  def user_params = params.expect(user: %i[name email_address password]).to_h.symbolize_keys

  def site_params = params.fetch(:site, {}).permit(:name, :logo, :locale, :time_zone, :currency).to_h.symbolize_keys
end
