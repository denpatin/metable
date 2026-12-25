module Demo
  PASSWORD = "password".freeze
  LOCALES = {
    "en" => {workspace: :Roastery, company: "Ember & Oak", project: "Roastery"},
    "ru" => {workspace: :Housing, company: "Северный квартал", project: "Дома"}
  }.freeze

  def self.load(locale, scale: 1.0, verbose: false)
    const_get(find(locale)[:workspace]).new(scale: scale, verbose: verbose).call
  end

  def self.install(locale)
    demo = find(locale)
    company = Company.create!(name: demo[:company])
    company.provision!
    company.tenant.within do
      project = Project.create!(name: demo[:project])
      project.provision!
      project.tenant.within { "#{load(locale, verbose: true).summary} /#{company.slug}-#{project.slug}/" }
    end
  end

  def self.find(locale) = LOCALES.fetch(locale.to_s) { raise ArgumentError, "no demo for #{locale}" }
end
