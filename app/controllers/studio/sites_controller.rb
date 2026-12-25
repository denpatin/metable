module Studio
  class SitesController < BaseController
    def show
      @pages = Page.ordered.to_a
    end

    def update
      error = Site.update(**site_params)
      redirect_to(studio_site_path, error ? {alert: error} : {notice: t("flash.saved")})
    end

    private

    def site_params
      params
        .fetch(:site, {})
        .permit(
          :name,
          :footer,
          :logo,
          :remove_logo,
          :locale,
          :time_zone,
          :currency,
          :accent,
          :upload_limit,
          :upload_kinds
        )
        .to_h
        .symbolize_keys
    end
  end
end
