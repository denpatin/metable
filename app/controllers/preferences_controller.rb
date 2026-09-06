class PreferencesController < ApplicationController
  def update
    locale = params[:locale].to_s
    Current.user.update!(locale: Site.locale?(locale) ? locale : nil)
    redirect_back(fallback_location: root_path, status: :see_other)
  end
end
