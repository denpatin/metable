module FieldType
  class CastError < StandardError
    attr_reader :key

    def initialize(key, **args)
      @key = key
      super(I18n.t("values.errors.#{key}", **args))
    end
  end

  TYPES = %w[
    text
    long_text
    email
    phone
    url
    secret
    integer
    decimal
    money
    percent
    rating
    date
    time
    datetime
    boolean
    choice
    multi_choice
    reference
    computed
    color
    image
    files
  ]
    .freeze

  GROUPS = {
    "text" => %w[text long_text email phone url secret],
    "numbers" => %w[integer decimal money percent rating],
    "dates" => %w[date time datetime],
    "choices" => %w[boolean choice multi_choice reference],
    "other" => %w[computed color image files]
  }.freeze

  COLUMNS = {
    "text" => [:string, {}],
    "long_text" => [:text, {}],
    "email" => [:string, {}],
    "phone" => [:string, {}],
    "url" => [:string, {}],
    "secret" => [:string, {}],
    "integer" => [:integer, {}],
    "decimal" => [:decimal, {precision: 15, scale: 2}],
    "money" => [:decimal, {precision: 15, scale: 2}],
    "percent" => [:decimal, {precision: 15, scale: 2}],
    "rating" => [:integer, {}],
    "date" => [:date, {}],
    "time" => [:time, {}],
    "datetime" => [:datetime, {}],
    "boolean" => [:boolean, {}],
    "choice" => [:string, {}],
    "multi_choice" => [:text, {}],
    "reference" => [:bigint, {}],
    "color" => [:string, {}],
    "image" => [:string, {}],
    "files" => [:text, {}]
  }.freeze

  CURRENCIES = {
    "USD" => "$",
    "EUR" => "€",
    "GBP" => "£",
    "RUB" => "₽",
    "TWD" => "NT$",
    "JPY" => "¥",
    "CNY" => "¥",
    "KRW" => "₩",
    "INR" => "₹",
    "UAH" => "₴",
    "KZT" => "₸",
    "CHF" => "CHF ",
    "CAD" => "C$",
    "AUD" => "A$",
    "SGD" => "S$",
    "HKD" => "HK$",
    "PLN" => "zł",
    "TRY" => "₺",
    "BRL" => "R$",
    "MXN" => "MX$"
  }.freeze

  STORED = COLUMNS.keys.freeze
  NUMERIC = %w[integer decimal money percent rating].freeze
  TEXTUAL = %w[text long_text choice multi_choice email phone url color image].freeze
  DATED = %w[date datetime].freeze
  GROUPABLE = %w[text integer decimal money percent rating date datetime boolean choice reference].freeze
  WITH_CHOICES = %w[choice multi_choice].freeze
  LISTS = %w[multi_choice files].freeze
  TRUTHY = %w[true 1 t yes y on].freeze
  FALSY = %w[false 0 f no n off].freeze
  EMAIL = URI::MailTo::EMAIL_REGEXP
  PHONE = /\A\+?[\d\s()-]{5,20}\z/
  COLOR = /\A#\h{6}\z/
  CLOCK = /\A([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?\z/

  def self.label(type) = I18n.t("field_types.#{type}.name")

  def self.hint(type) = I18n.t("field_types.#{type}.hint")

  def self.group_label(group) = I18n.t("field_types.groups.#{group}")

  def self.grouped_options = GROUPS.map { |group, keys| [group_label(group), keys.map { |key| [label(key), key] }] }

  def self.column(type) = COLUMNS.fetch(type)

  def self.cast(type, raw)
    return nil if blank?(raw)
    case type
    when "text", "choice"
      raw.to_s.strip
    when "color"
      cast_matching(raw, COLOR, :color).downcase
    when "long_text", "secret"
      raw.to_s
    when "email"
      cast_matching(raw, EMAIL, :email).downcase
    when "phone"
      cast_matching(raw, PHONE, :phone)
    when "url", "image"
      cast_url(raw)
    when "integer", "reference"
      cast_integer(raw)
    when "decimal", "money", "percent"
      cast_decimal(raw)
    when "rating"
      cast_rating(raw)
    when "boolean"
      cast_boolean(raw)
    when "date"
      cast_date(raw)
    when "time"
      cast_time(raw)
    when "datetime"
      cast_datetime(raw)
    when "multi_choice"
      cast_list(raw)
    when "files"
      cast_files(raw)
    when "computed"
      raw
    else
      raise CastError.new(:unknown, type: type)
    end
  end

  def self.serialize(type, value)
    return nil if value.nil?
    case type
    when "date"
      value.respond_to?(:iso8601) ? value.iso8601 : value.to_s
    when "datetime"
      value.respond_to?(:utc) ? value.utc.iso8601 : value.to_s
    when "time"
      value.respond_to?(:strftime) ? value.strftime("%H:%M") : value.to_s
    when "boolean"
      value == true ? "true" : value == false ? "false" : value.to_s
    when "decimal", "money", "percent"
      value.is_a?(BigDecimal) ? value.to_s("F") : value.to_s
    when "multi_choice", "files"
      value.is_a?(Array) ? value.to_json : value.to_s
    else
      value.to_s
    end
  end

  def self.load(type, stored)
    return nil if stored.nil?
    case type
    when "multi_choice"
      cast_list(stored)
    when "files"
      cast_files(stored)
    when "time"
      stored.respond_to?(:strftime) ? stored.strftime("%H:%M") : stored.to_s
    else
      stored
    end
  end

  def self.dump(type, value)
    LISTS.include?(type) ? serialize(type, value) : value
  end

  def self.display(type, value, currency: nil)
    return "" if value.nil?
    case type
    when "boolean"
      I18n.t(value ? "values.yes" : "values.no")
    when "date"
      value.respond_to?(:strftime) ? I18n.l(value.to_date) : value.to_s
    when "datetime"
      value.respond_to?(:strftime) ? I18n.l(value.in_time_zone, format: :default) : value.to_s
    when "money"
      value.is_a?(Numeric) ? number.number_to_currency(value, unit: CURRENCIES.fetch(currency.to_s, "#{currency} ")) : value
        .to_s
    when "percent"
      value.is_a?(Numeric) ? number.number_to_percentage(value, precision: 2, strip_insignificant_zeros: true) : value
        .to_s
    when "rating"
      value.is_a?(Integer) ? "★" * value.clamp(0, 5) + "☆" * (5 - value.clamp(0, 5)) : value.to_s
    when "secret"
      "••••••"
    when "multi_choice"
      Array(value).join(", ")
    when "files"
      display_files(value)
    when "integer"
      value.is_a?(Integer) ? number.number_to_delimited(value) : value.to_s
    when "decimal", "computed"
      display_number(value)
    else
      value.to_s
    end
  end

  def self.display_number(value)
    return I18n.l(value) if value.is_a?(Date)
    return value.to_s unless value.is_a?(Numeric)
    return number.number_to_delimited(value) if value.is_a?(Integer)
    number.number_to_rounded(
      value,
      precision: 2,
      strip_insignificant_zeros: true,
      delimiter: I18n.t("number.format.delimiter")
    )
  end

  def self.number = ActiveSupport::NumberHelper

  def self.blank?(raw) = raw.nil? ||
    (raw.is_a?(String) && raw.strip.empty?) ||
    (raw.is_a?(Array) && raw.all? { |v| blank?(v) })

  def self.cast_matching(raw, pattern, key)
    text = raw.to_s.strip
    raise CastError.new(key) unless text.match?(pattern)
    text
  end

  def self.cast_url(raw)
    text = raw.to_s.strip
    uri = URI.parse(text)
    raise CastError.new(:url_scheme) unless uri.is_a?(URI::HTTP) && uri.host.present?
    text
  rescue URI::InvalidURIError
    raise CastError.new(:url)
  end

  def self.cast_integer(raw)
    return raw if raw.is_a?(Integer)
    Integer(raw.to_s.strip, 10)
  rescue ArgumentError, TypeError
    raise CastError.new(:integer)
  end

  def self.cast_decimal(raw)
    return raw if raw.is_a?(BigDecimal)
    BigDecimal(raw.to_s.strip.delete(" ").tr(",", "."))
  rescue ArgumentError, TypeError
    raise CastError.new(:decimal)
  end

  def self.cast_rating(raw)
    value = cast_integer(raw)
    raise CastError.new(:rating) unless value.between?(1, 5)
    value
  rescue CastError
    raise CastError.new(:rating)
  end

  def self.cast_boolean(raw)
    return raw if raw == true || raw == false
    text = raw.to_s.strip.downcase
    return true if TRUTHY.include?(text)
    return false if FALSY.include?(text)
    raise CastError.new(:boolean)
  end

  def self.cast_date(raw)
    return raw if raw.is_a?(Date) && !raw.is_a?(DateTime)
    Date.iso8601(raw.to_s.strip)
  rescue ArgumentError, TypeError
    raise CastError.new(:date)
  end

  def self.cast_time(raw)
    return raw.strftime("%H:%M") if raw.respond_to?(:strftime)
    cast_matching(raw, CLOCK, :time)[0, 5]
  end

  def self.cast_datetime(raw)
    return raw if raw.is_a?(ActiveSupport::TimeWithZone) || raw.is_a?(Time)
    Time.zone.iso8601(raw.to_s.strip.sub(" ", "T"))
  rescue ArgumentError, TypeError
    raise CastError.new(:datetime)
  end

  def self.cast_files(raw)
    list = raw.is_a?(Array) ? raw : raw.to_s.start_with?("[") ? JSON.parse(raw.to_s) : raw.to_s.split(/\s*[;,]\s*/)
    list = list.reject { |v| blank?(v) }
    entries = list.all?(Hash) ? list.filter_map { |v| file_entry(v) } : Uploads.entries(list)
    entries.empty? ? nil : entries
  rescue JSON::ParserError
    raise CastError.new(:files)
  end

  def self.file_entry(hash)
    id = hash["id"].to_i
    return nil unless id.positive?
    {"id" => id, "name" => hash["name"].to_s, "type" => hash["type"].to_s, "size" => hash["size"].to_i}
  end

  def self.display_files(value)
    return value.to_s unless value.is_a?(Array)
    value.filter_map { |entry| entry["name"] if entry.is_a?(Hash) }.join(", ")
  end

  def self.cast_list(raw)
    list = raw.is_a?(Array) ? raw : raw.to_s.start_with?("[") ? JSON.parse(raw.to_s) : raw.to_s.split(/\s*[;,]\s*/)
    list = list.map { |v| v.to_s.strip }.reject(&:empty?).uniq
    list.empty? ? nil : list
  rescue JSON::ParserError
    raise CastError.new(:list)
  end
end
