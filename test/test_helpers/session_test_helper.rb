module SessionTestHelper
  def cookie = Session.cookie(Tenant.current.company_id)

  def sign_in_as(user)
    Current.session = user.sessions.create!

    ActionDispatch::TestRequest.create.cookie_jar.tap do |cookie_jar|
      cookie_jar.signed[cookie] = Current.session.token
      cookies[cookie] = cookie_jar[cookie]
    end
  end

  def sign_out
    Current.session&.destroy!
    cookies.delete(cookie)
  end
end

module ForgetsSettingsAfterRequests
  def process(...)
    super.tap { Current.forget_tenant }
  end
end

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include(SessionTestHelper)

  setup do
    integration_session.default_url_options = {script_name: "/acme-main"}
  end

  ActionDispatch::Integration::Session.prepend(ForgetsSettingsAfterRequests)
end
