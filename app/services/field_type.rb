module FieldType
  class CastError < StandardError
    attr_reader :key

    def initialize(key, **)
      @key = key
      super(I18n.t("values.errors.#{key}", **))
    end
  end

  Trait = Data.define(:group, :column, :cast, :roles)
  DECIMAL = [:decimal, {precision: 15, scale: 2}].freeze

  TRAITS = {
    "text" => Trait.new("text", [:string, {}], :line, %i[textual groupable free]),
    "long_text" => Trait.new("text", [:text, {}], :raw, %i[textual free]),
    "email" => Trait.new("text", [:string, {}], :email, %i[textual]),
    "phone" => Trait.new("text", [:string, {}], :phone, %i[textual]),
    "url" => Trait.new("text", [:string, {}], :url, %i[textual]),
    "secret" => Trait.new("text", [:string, {}], :raw, %i[free]),
    "integer" => Trait.new("numbers", [:integer, {}], :integer, %i[numeric whole groupable]),
    "decimal" => Trait.new("numbers", DECIMAL, :decimal, %i[numeric groupable]),
    "money" => Trait.new("numbers", DECIMAL, :decimal, %i[numeric groupable]),
    "percent" => Trait.new("numbers", DECIMAL, :decimal, %i[numeric groupable]),
    "rating" => Trait.new("numbers", [:integer, {}], :rating, %i[numeric whole groupable]),
    "date" => Trait.new("dates", [:date, {}], :date, %i[dated groupable]),
    "time" => Trait.new("dates", [:time, {}], :time, []),
    "datetime" => Trait.new("dates", [:datetime, {}], :datetime, %i[dated groupable]),
    "boolean" => Trait.new("choices", [:boolean, {}], :boolean, %i[groupable]),
    "choice" => Trait.new("choices", [:string, {}], :line, %i[textual groupable listed]),
    "multi_choice" => Trait.new("choices", [:text, {}], :list, %i[textual listed list]),
    "reference" => Trait.new("choices", [:bigint, {}], :integer, %i[whole groupable]),
    "computed" => Trait.new("other", nil, :kept, []),
    "color" => Trait.new("other", [:string, {}], :color, %i[textual]),
    "image" => Trait.new("other", [:string, {}], :url, %i[textual]),
    "files" => Trait.new("other", [:text, {}], :files, %i[list])
  }.freeze

  TYPES = TRAITS.keys.freeze
  GROUPS = TYPES.group_by { |type| TRAITS[type].group }.freeze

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

  module Predicates
    TYPES.each { |type| define_method(:"#{type}?") { field_type == type } unless %w[text list].include?(type) }

    def textual? = FieldType.role?(field_type, :textual)

    def numeric? = FieldType.role?(field_type, :numeric)

    def whole? = FieldType.role?(field_type, :whole)

    def numbered? = numeric? || whole?

    def dated? = FieldType.role?(field_type, :dated)

    def groupable? = FieldType.role?(field_type, :groupable)

    def list? = FieldType.role?(field_type, :list)

    def with_choices? = FieldType.role?(field_type, :listed)

    def free? = FieldType.role?(field_type, :free)

    def stored? = !computed?
  end

  def self.role?(type, role) = TRAITS[type]&.roles&.include?(role) || false

  def self.with_role(role) = TYPES.select { |type| role?(type, role) }

  def self.label(type) = I18n.t("field_types.#{type}.name")

  def self.hint(type) = I18n.t("field_types.#{type}.hint")

  def self.group_label(group) = I18n.t("field_types.groups.#{group}")

  def self.grouped_options = GROUPS.map { |group, keys| [group_label(group), keys.map { |key| [label(key), key] }] }

  def self.column(type) = TRAITS.fetch(type).column

  def self.cast(type, raw)
    return nil if Caster.blank?(raw)

    trait = TRAITS[type] || raise(CastError.new(:unknown, type: type))
    Caster.public_send(trait.cast, raw)
  end

  def self.serialize(type, value)
    case value
    when nil
      nil
    when Time, DateTime, ActiveSupport::TimeWithZone
      type == "time" ? value.strftime("%H:%M") : value.utc.iso8601
    when Date
      value.iso8601
    when BigDecimal
      value.to_s("F")
    when Array
      value.to_json
    else
      value.to_s
    end
  end

  def self.load(type, stored)
    return nil if stored.nil?
    return Caster.public_send(TRAITS.fetch(type).cast, stored) if role?(type, :list)

    type == "time" ? Caster.time(stored) : stored
  end

  def self.dump(type, value) = role?(type, :list) ? serialize(type, value) : value

  def self.display(...) = Formatter.display(...)
end
