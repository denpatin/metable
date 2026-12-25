module Studio
  class BaseController < ApplicationController
    before_action :require_manager!
    before_action :wait_for_switch, unless: -> { request.get? || request.head? }
    rescue_from ActiveRecord::StatementInvalid, with: :database_refused

    private

    def wait_for_switch
      redirect_back_or_to(studio_root_path, alert: t("storage.busy")) if Switch.active.exists?
    end

    def persist(record, notice:, on_failure: nil)
      if record.save
        redirect_to(yield, notice: notice)
      else
        redirect_to(on_failure || yield, alert: record.errors.full_messages.to_sentence)
      end
    end

    def database_refused(error)
      redirect_back_or_to(
        studio_root_path,
        alert: t("flash.database_refused", message: error.message.lines.first.to_s.strip)
      )
    end
  end
end
