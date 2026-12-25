module Studio
  class ActivitiesController < BaseController
    def index
      @report = ActivityReport.new(params)
      @users = User.order(:name).to_a
      @tables = MetaTable.order(:label).to_a
      @activities = Activity.warm_labels(@report.activities, store)
      @by_day = @report.by_day
      @by_user = @report.by_user
      @by_table = @report.by_table(@tables)
    end

    def undo
      activity = Activity.find(params.expect(:id))
      result = activity.undoable? ? activity.undo(store) : Store::Result.failure(:not_undoable)
      if result.ok?
        redirect_back_or_to(
          studio_activities_path,
          notice: t("flash.restored", name: activity.label, key: activity.record_key)
        )
      else
        redirect_back_or_to(
          studio_activities_path,
          alert: t(
            "flash.not_restored",
            reason: result
              .errors
              .map do |k, v|
                "#{k} #{v}"
              end
              .join(", ")
          )
        )
      end
    end
  end
end
