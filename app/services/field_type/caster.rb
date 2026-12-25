module FieldType
  module Caster
    extend self

    TRUTHY = %w[true 1 t yes y on].freeze
    FALSY = %w[false 0 f no n off].freeze
    PHONE = /\A\+?[\d\s()-]{5,20}\z/
    COLOR = /\A#\h{6}\z/
    CLOCK = /\A([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?\z/

    def blank?(raw)
      case raw
      when nil
        true
      when String
        raw.strip.empty?
      when Array
        raw.all? { |item| blank?(item) }
      else
        false
      end
    end

    def kept(raw) = raw

    def raw(raw) = raw.to_s

    def line(raw) = raw.to_s.strip

    def email(raw) = matching(raw, URI::MailTo::EMAIL_REGEXP, :email).downcase

    def phone(raw) = matching(raw, PHONE, :phone)

    def color(raw) = matching(raw, COLOR, :color).downcase

    def url(raw)
      text = line(raw)
      uri = URI.parse(text)
      raise CastError, :url_scheme unless uri.is_a?(URI::HTTP) && uri.host.present?

      text
    rescue URI::InvalidURIError
      raise CastError, :url
    end

    def integer(raw)
      raw.is_a?(Integer) ? raw : Integer(line(raw), 10)
    rescue ArgumentError
      raise CastError, :integer
    end

    def decimal(raw)
      raw.is_a?(BigDecimal) ? raw : BigDecimal(line(raw).delete(" ").tr(",", "."))
    rescue ArgumentError
      raise CastError, :decimal
    end

    def rating(raw)
      value = Integer(line(raw), 10, exception: false)
      raise CastError, :rating unless value&.between?(1, 5)

      value
    end

    def boolean(raw)
      text = line(raw).downcase
      return true if TRUTHY.include?(text)
      return false if FALSY.include?(text)

      raise CastError, :boolean
    end

    def date(raw)
      raw.instance_of?(Date) ? raw : Date.iso8601(line(raw))
    rescue Date::Error
      raise CastError, :date
    end

    def time(raw)
      raw.respond_to?(:strftime) ? raw.strftime("%H:%M") : matching(raw, CLOCK, :time)[0, 5]
    end

    def datetime(raw)
      raw.acts_like?(:time) ? raw : Time.zone.iso8601(line(raw).sub(" ", "T"))
    rescue ArgumentError
      raise CastError, :datetime
    end

    def list(raw)
      split(raw).map { |item| line(item) }.compact_blank.uniq.presence
    rescue JSON::ParserError
      raise CastError, :list
    end

    def files(raw)
      items = split(raw).reject { |item| blank?(item) }
      entries = items.all?(Hash) ? items.filter_map { |item| file_entry(item) } : Uploads.entries(items)
      entries.presence
    rescue JSON::ParserError
      raise CastError, :files
    end

    private

    def matching(raw, pattern, key)
      text = line(raw)
      raise CastError, key unless text.match?(pattern)

      text
    end

    def split(raw)
      return raw if raw.is_a?(Array)

      text = raw.to_s
      text.start_with?("[") ? JSON.parse(text) : text.split(/\s*[;,]\s*/)
    end

    def file_entry(hash)
      id = hash["id"].to_i
      return nil unless id.positive?

      {"id" => id, "name" => hash["name"].to_s, "type" => hash["type"].to_s, "size" => hash["size"].to_i}
    end
  end
end
