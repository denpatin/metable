module FieldType
  module Formatter
    extend self

    STARS = 5

    def display(type, value, currency: nil)
      return "" if value.nil?

      case type
      when "secret"
        "••••••"
      when "boolean"
        I18n.t(value ? "values.yes" : "values.no")
      when "money", "percent", "rating"
        value.is_a?(Numeric) ? quantity(type, value, currency) : value.to_s
      when "files"
        file_names(value)
      when "integer", "decimal", "computed", "date", "datetime"
        plain(value)
      else
        value.is_a?(Array) ? value.join(", ") : value.to_s
      end
    end

    def plain(value)
      case value
      when Integer
        number.number_to_delimited(value)
      when Numeric
        number.number_to_rounded(
          value,
          precision: 2,
          strip_insignificant_zeros: true,
          delimiter: I18n.t("number.format.delimiter")
        )
      when Time, ActiveSupport::TimeWithZone
        I18n.l(value.in_time_zone, format: :default)
      when Date
        I18n.l(value)
      else
        value.to_s
      end
    end

    private

    def number = ActiveSupport::NumberHelper

    def quantity(type, value, currency)
      case type
      when "money"
        number.number_to_currency(value, unit: CURRENCIES.fetch(currency.to_s, "#{currency} "), precision: 2)
      when "percent"
        number.number_to_percentage(value, precision: 2, strip_insignificant_zeros: true)
      else
        filled = value.to_i.clamp(0, STARS)
        ("★" * filled) + ("☆" * (STARS - filled))
      end
    end

    def file_names(value)
      return value.to_s unless value.is_a?(Array)

      value.filter_map { |entry| entry["name"] if entry.is_a?(Hash) }.join(", ")
    end
  end
end
