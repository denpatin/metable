class Current < ActiveSupport::CurrentAttributes
  attribute :session, :store, :settings, :data_state, :latest_activity
  TENANT = {store: nil, settings: nil, data_state: nil, latest_activity: nil}.freeze

  def self.forget_tenant = TENANT.each_key { |name| public_send(:"#{name}=", nil) }

  delegate :user, to: :session, allow_nil: true
end
