module Studio
  class DatabasesController < BaseController
    def show
      @materialized = DataMode.materialized?
      @tables = MetaTable.includes(fields: {relation: :target_table}).order(:id).to_a
      @report = Materializer::Preflight.new.run unless @materialized
      @counts = @tables.to_h { |t| [t.id, store.count(t)] }
      @switches = Activity.where(subject: "database").includes(:user).recent.limit(5).to_a
      @files, @bytes = Uploads.stats
    end

    def sweep
      redirect_to(studio_database_path, notice: t("storage.flash.swept", count: Uploads.sweep))
    end

    def materialize
      report = Materializer::Apply.new(force: params[:force] == "true", backup: true).call
      cleared = t("storage.flash.cleared", count: report.dangling.size) if report.dangling.any?
      redirect_to(studio_database_path, notice: t("storage.flash.applied", count: MetaTable.count, cleared: cleared))
    rescue Materializer::Blocked => e
      redirect_to(studio_database_path, alert: e.message)
    rescue Materializer::Error => e
      redirect_to(studio_database_path, alert: t("storage.flash.apply_failed", message: e.message))
    end

    def revert
      Materializer::Revert.new(backup: true).call
      redirect_to(studio_database_path, notice: t("storage.flash.reverted"))
    rescue Materializer::Error => e
      redirect_to(studio_database_path, alert: t("storage.flash.revert_failed", message: e.message))
    end

    def backup
      send_data(
        JSON.pretty_generate(Backup.build(store)),
        filename: "metable-#{Time.current.strftime("%Y%m%d-%H%M%S")}.json",
        type: "application/json"
      )
    end
  end
end
