class Current < ActiveSupport::CurrentAttributes
  attribute :session, :store, :settings
  delegate :user, to: :session, allow_nil: true
end
