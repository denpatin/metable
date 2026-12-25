Rails.application.config.to_prepare do
  ActiveStorage::BaseController.before_action do
    next head(:not_found) if Tenant.selected.nil?

    unless Session.entering(cookies.signed[Session.cookie(Tenant.current.company_id)])
      redirect_to("#{request.script_name}/session/new")
    end
  end
end
