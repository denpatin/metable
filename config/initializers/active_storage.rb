Rails.application.config.to_prepare do
  ActiveStorage::BaseController.before_action do
    unless Session.exists?(id: cookies.signed[:session_id])
      redirect_to(Rails.application.routes.url_helpers.new_session_path)
    end
  end
end
