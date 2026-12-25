module Studio
  class DatabasesController < BaseController
    include Downloads

    def show
      @switch = Switch.latest
      @materialized = DataMode.materialized?
      @tables = MetaTable.includes(fields: {relation: :target_table}).order(:id).to_a
      @report = Materializer::Preflight.latest unless @materialized
      @counts = store.counts(@tables)
      @switches = Activity.where(subject: "database").includes(:user).recent.limit(5).to_a
      @files, @bytes = Uploads.stats
    end

    def sweep
      redirect_to(studio_database_path, notice: t("storage.flash.swept", count: Uploads.sweep))
    end

    def materialize = start("apply", force: params[:force] == "true")

    def revert = start("revert")

    def progress
      render(partial: "studio/databases/progress", locals: {switch: Switch.latest}, layout: false)
    end

    def backup
      name = "metable-#{Time.current.strftime("%Y%m%d-%H%M%S")}.json"
      download(name, type: "application/json") { |file| Backup.dump(file, store) }
    end

    private

    def start(direction, **)
      started = Switch.start(direction, user: Current.user, **)
      redirect_to(studio_database_path, started ? {} : {alert: t("storage.busy")})
    end
  end
end
