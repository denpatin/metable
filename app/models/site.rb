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
  ACCENT = "#2563eb"
  COLOR = /\A#\h{6}\z/
  DATA_URL = /\Adata:(?<type>[\w\/+.-]+);base64,(?<data>[A-Za-z0-9+\/=]+)\z/

  def name = Setting.get("site_name").presence || "Metable"

  def footer = Setting.get("site_footer").to_s

  def logo = Setting.get("site_logo").presence

  def logo_digest = logo && Digest::MD5.hexdigest(logo)[0, 12]

  def logo_file
    match = logo&.match(DATA_URL)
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

  def update(
    name: nil,
    footer: nil,
    logo: nil,
    remove_logo: false,
    locale: nil,
    time_zone: nil,
    currency: nil,
    accent: nil,
    upload_limit: nil,
    upload_kinds: nil
  )
    Setting.set("site_name", name.to_s.strip) unless name.nil?
    Setting.set("site_footer", footer.to_s.strip) unless footer.nil?
    Setting.set("site_locale", locale) if locale?(locale)
    Setting.set("site_time_zone", time_zone) if ActiveSupport::TimeZone[time_zone.to_s]
    Setting.set("site_currency", currency) if FieldType::CURRENCIES.key?(currency)
    Setting.set("site_accent", accent.downcase) if accent.to_s.match?(COLOR)
    if upload_limit.to_s.match?(/\A\d+\z/)
      Setting.set("site_upload_limit", upload_limit.to_i.clamp(1, Uploads::MAX_LIMIT))
    end

    Setting.set("site_upload_kinds", upload_kinds) if Uploads::KINDS.include?(upload_kinds)
    Setting.set("site_logo", nil) if remove_logo
    attach_logo(logo) if logo.present?
    nil
  rescue ArgumentError => e
    e.message
  end

  private

  def attach_logo(upload)
    type = upload.content_type.to_s
    raise ArgumentError, I18n.t("company.errors.logo_type") unless LOGO_TYPES.include?(type)
    raise ArgumentError, I18n.t("company.errors.logo_size", kb: LOGO_LIMIT / 1.kilobyte) if upload.size > LOGO_LIMIT
    Setting.set("site_logo", "data:#{type};base64,#{Base64.strict_encode64(upload.read)}")
  end
end
