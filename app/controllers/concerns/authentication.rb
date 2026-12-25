module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :require_authentication
    helper_method :authenticated?, :company_home
  end

  class_methods do
    def allow_unauthenticated_access(**)
      skip_before_action(:require_authentication, **)
    end
  end

  private

  def current_company = request.env["metable.company"]

  def company_home = "/#{current_company.slug}/"

  def authenticated?
    resume_session
  end

  def require_authentication
    resume_session || request_authentication
  end

  def resume_session
    Current.session ||= find_session_by_cookie
  end

  def find_session_by_cookie
    Session.entering(session_token)
  end

  def request_authentication
    return redirect_to(company_home) if in_project? && Session.exists?(token: session_token)

    session[return_key] = request.url
    redirect_to(new_session_path)
  end

  def after_authentication_url
    session.delete(return_key) || root_url
  end

  def start_new_session_for(user)
    remember(user.sessions.create!(user_agent: request.user_agent, ip_address: request.remote_ip))
  end

  def remember(session, company: current_company)
    Current.session = session
    cookies.signed.permanent[Session.cookie(company.id)] = {value: session.token, httponly: true, same_site: :lax}
  end

  def session_token = current_company && cookies.signed[Session.cookie(current_company.id)]

  def return_key = "return_to_#{current_company.id}"

  def terminate_session
    Current.session.destroy
    cookies.delete(Session.cookie(current_company.id))
  end
end
