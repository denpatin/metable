class Company < RegistryRecord
  RESERVED = %w[
    admin
    api
    app
    assets
    cable
    favicon
    find
    health
    help
    icon
    logo
    login
    preference
    public
    rails
    robots
    session
    setup
    signup
    static
    status
    studio
    support
    up
    uploads
    www
  ]
    .freeze

  normalizes :name, with: -> (name) { name.strip }
  before_validation :derive_slug, on: :create
  validates :name, presence: true, length: {maximum: 80}
  validates :slug, presence: true, uniqueness: true, format: {with: /\A[a-z][a-z0-9]{0,29}\z/}

  scope :ready, -> { where.not(ready_at: nil) }

  def tenant = Tenant.new(company_id: id, project_id: nil)

  def provision!
    tenant.create
    yield if block_given?
    update!(ready_at: Time.current)
  rescue StandardError
    tenant.drop
    destroy!
    raise
  end

  private

  def derive_slug
    self.slug = Slug.from(name, fallback: "company", separator: "", taken: Company.pluck(:slug) + RESERVED)
  end
end
