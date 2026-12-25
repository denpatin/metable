class Signup
  include ActiveModel::Model

  attr_accessor :name, :email_address, :password, :site, :origin
  attr_reader :company, :session

  validates :name, presence: true
  validates :email_address, presence: true, format: {with: URI::MailTo::EMAIL_REGEXP}
  validates :password, length: {in: 8..72}
  validate :company_named

  def self.open? = Rails.configuration.x.signup == "open" || Company.none?

  def self.human_attribute_name(...) = User.human_attribute_name(...)

  def initialize(attributes = {})
    super
    @company = Company.new(name: site[:name])
  end

  def save
    return false if invalid?

    company.save!
    company.provision! { company.tenant.within { populate } }
    true
  end

  private

  def populate
    Site.update(**site)
    user = User.create!(name: name, email_address: email_address, password: password, role: "admin")
    @session = user.sessions.create!(**origin.to_h)
  end

  def company_named
    company.errors.full_messages.each { |message| errors.add(:base, message) } if company.invalid?
  end
end
