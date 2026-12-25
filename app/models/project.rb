class Project < ApplicationRecord
  has_many :memberships, dependent: :delete_all
  has_many :users, through: :memberships

  normalizes :name, with: -> (name) { name.strip }
  before_validation :derive_slug, on: :create
  validates :name, presence: true, length: {maximum: 80}
  validates :slug, presence: true, uniqueness: true, format: {with: /\A[a-z][a-z0-9-]{0,29}\z/}

  scope :ready, -> { where.not(ready_at: nil) }
  scope :ordered, -> { order(:name, :id) }

  def tenant = Tenant.current.with(project_id: id)

  def provision!
    tenant.create
    tenant.within { DataState.current }
    update!(ready_at: Time.current)
  rescue StandardError
    tenant.drop
    destroy!
    raise
  end

  def remove!
    destroy!
    tenant.drop
  end

  private

  def derive_slug
    self.slug = Slug.from(name, fallback: "project", taken: Project.pluck(:slug))
  end
end
