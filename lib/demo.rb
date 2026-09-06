module Demo
  PASSWORD = "password"
  LOCALES = {"en" => :Roastery, "ru" => :Housing}.freeze

  def self.load(locale, scale: 1.0, verbose: false)
    name = LOCALES.fetch(locale.to_s) { raise ArgumentError, "no demo for #{locale}" }
    const_get(name).new(scale: scale, verbose: verbose).call
  end
end
