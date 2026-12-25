module Site
  extend self

  LOCALES = {
    "en" => {name: "English", flag: "🇺🇸", currency: "USD", time_zone: "America/New_York"},
    "ru" => {name: "Русский", flag: "🇷🇺", currency: "RUB", time_zone: "Europe/Moscow"},
    "zh-TW" => {name: "臺灣華語", flag: "🇹🇼", currency: "TWD", time_zone: "Asia/Taipei"},
    "de" => {name: "Deutsch", flag: "🇩🇪", currency: "EUR", time_zone: "Europe/Berlin"}
  }.freeze
  LOGO_TYPES = %w[image/png image/jpeg image/svg+xml image/webp].freeze
  LOGO_LIMIT = 300.kilobytes
  ACCENT = "#2563eb".freeze
  COLOR = /\A#\h{6}\z/
  ACCEPTED = {
    name: -> (value) { value&.strip },
    footer: -> (value) { value&.strip },
    locale: -> (value) { value if LOCALES.key?(value) },
    time_zone: -> (value) { value if value && ActiveSupport::TimeZone[value] },
    currency: -> (value) { value if FieldType::CURRENCIES.key?(value) },
    accent: -> (value) { value.downcase if value&.match?(COLOR) },
    upload_limit: -> (value) { value.to_i.clamp(1, Uploads::MAX_LIMIT) if value.to_s.match?(/\A\d+\z/) },
    upload_kinds: -> (value) { value if Uploads::KINDS.include?(value) }
  }.freeze
  DATA_URL = %r{\Adata:(?<type>[\w/+.-]+);base64,(?<data>[A-Za-z0-9+/=]+)\z}

  def name = Setting.get("site_name").presence || "Metable"

  def footer = Setting.get("site_footer").to_s

  def logo_digest = Setting.get("site_logo_digest").presence

  def logo_file
    match = Setting.where(name: "site_logo").pick(:value)&.match(DATA_URL)
    [match[:type], Base64.strict_decode64(match[:data])] if match
  rescue ArgumentError
    nil
  end

  def locale = LOCALES.key?(Setting.get("site_locale")) ? Setting.get("site_locale") : I18n.default_locale.to_s

  def time_zone = Setting.get("site_time_zone").presence || "UTC"

  def currency = FieldType::CURRENCIES.key?(Setting.get("site_currency")) ? Setting.get("site_currency") : "USD"

  def accent = Setting.get("site_accent").presence || ACCENT

  def upload_limit
    mb = Setting.get("site_upload_limit").to_i
    mb.positive? ? mb.clamp(1, Uploads::MAX_LIMIT) : Uploads::DEFAULT_LIMIT
  end

  def upload_kinds
    kind = Setting.get("site_upload_kinds")
    Uploads::KINDS.include?(kind) ? kind : Uploads::DEFAULT_KIND
  end

  def locale?(code) = LOCALES.key?(code.to_s)

  def update(logo: nil, remove_logo: false, **values)
    Setting.store(values.to_h { |name, value| ["site_#{name}", ACCEPTED.fetch(name).call(value)] }.compact)
    remove_logo! if remove_logo
    attach_logo(logo) if logo.present?
    nil
  rescue ArgumentError => e
    e.message
  end

  def store_logo(type, bytes)
    Setting.store(
      "site_logo" => "data:#{type};base64,#{Base64.strict_encode64(bytes)}",
      "site_logo_digest" => Digest::SHA256.hexdigest(bytes)[0, 12]
    )
  end

  private

  def remove_logo! = Setting.store("site_logo" => nil, "site_logo_digest" => nil)

  def attach_logo(upload)
    type = upload.content_type.to_s
    raise ArgumentError, I18n.t("company.errors.logo_type") unless LOGO_TYPES.include?(type)
    raise ArgumentError, I18n.t("company.errors.logo_size", kb: LOGO_LIMIT / 1.kilobyte) if upload.size > LOGO_LIMIT

    store_logo(type, upload.read)
  end
end
