module Auditable
  extend ActiveSupport::Concern

  included do
    after_create { audit("create") }
    after_update { audit("update") if audit_changes.any? }
    after_destroy { audit("destroy") }
  end

  private

  def audit(action)
    Activity.log!(
      action,
      audit_subject,
      label: audit_label,
      table: audit_table,
      diff: action == "update" ? audit_changes : nil
    )
  end

  def audit_changes = saved_changes.except("id", "created_at", "updated_at", *self.class::AUDIT_IGNORE)

  def audit_table = nil
end
