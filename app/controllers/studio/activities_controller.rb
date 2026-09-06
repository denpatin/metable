module Studio
  class ActivitiesController < BaseController
    def index
      @report = ActivityReport.new(params)
      @users = User.order(:name).to_a
      @tables = MetaTable.order(:label).to_a
      @activities = Activity.warm_labels(@report.activities, store)
      @by_day = @report.by_day
      @by_user = @report.by_user(@users)
      @by_table = @report.by_table(@tables)
    end

    def undo
      activity = Activity.find(params[:id])
      result = activity.undoable? ? activity.undo(store) : Store::Result.failure(:not_undoable)
      if result.ok?
        redirect_back(
          fallback_location: studio_activities_path,
          notice: t("flash.restored", name: activity.label, key: activity.record_key)
        )
      else
        redirect_back(
          fallback_location: studio_activities_path,
          alert: t("flash.not_restored", reason: result.errors.map { |k, v| "#{k} #{v}" }.join(", "))
        )
      end
    end
  end
end
