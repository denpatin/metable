class Session < ApplicationRecord
  has_secure_token
  belongs_to :user

  def self.cookie(company_id) = "session_#{company_id}"

  def self.entering(token)
    session = eager_load(:user).find_by(token: token) if token.present?
    session if session&.user&.enters?(Tenant.current.project_id)
  end
end
