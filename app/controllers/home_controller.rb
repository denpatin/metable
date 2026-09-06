class HomeController < ApplicationController
  def index
    redirect_to(Current.user.manager_or_above? ? studio_root_path : app_root_path)
  end
end
