class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :activities, dependent: :nullify
  belongs_to :created_by, class_name: "User", optional: true
  has_many :created_users, class_name: "User", foreign_key: :created_by_id, dependent: :nullify, inverse_of: :created_by

  enum :role, {user: 0, manager: 1, admin: 2}, validate: true

  normalizes :email_address, with: -> (e) { e.strip.downcase }
  normalizes :locale, with: -> (l) { l.presence }
  validates :email_address, presence: true, uniqueness: true, format: {with: URI::MailTo::EMAIL_REGEXP}
  validates :name, presence: true
  validates :password, length: {minimum: 8}, allow_nil: true
  validates :locale, inclusion: {in: Site::LOCALES.keys}, allow_nil: true

  scope :ordered, -> { order(:role, :name) }

  def manager_or_above? = manager? || admin?

  def role_label = I18n.t("roles.#{role}")

  def manageable_roles = admin? ? self.class.roles.keys : %w[user]

  def manageable_users = admin? ? self.class.all : created_users

  def can_manage?(other) = other != self && manageable_users.exists?(other.id) && manageable_roles.include?(other.role)
end
