require "net/http"
require "resolv"

module ExternalSource
  extend self

  class Error < StandardError
  end

  LIMIT = 1_000_000
  CACHE = ActiveSupport::Cache::MemoryStore.new(size: 8.megabytes)
  Result = Data.define(:data, :error) do
    def initialize(data: nil, error: nil) = super

    def ok? = error.nil?
  end

  def read(url, ttl: 60)
    CACHE.fetch(url.to_s, expires_in: ttl.to_i.seconds) { Result.new(data: fetch(url)) }
  rescue Error, SocketError, IOError, SystemCallError, Timeout::Error, JSON::ParserError, OpenSSL::SSL::SSLError => e
    Result.new(error: e.message.lines.first.to_s.strip).tap {
      CACHE.write(url.to_s, it, expires_in: [ttl, 15].min.seconds)
    }
  end

  def value(data, path)
    path.to_s.scan(/[^.\[\]]+/).reduce(data) do |node, segment|
      case node
      when Hash
        node[segment]
      when Array
        segment.match?(/\A\d+\z/) ? node[segment.to_i] : nil
      end
    end
  end

  def paths(data, prefix = "", out = [])
    case data
    when Hash
      data.each { |key, child| paths(child, prefix.empty? ? key.to_s : "#{prefix}.#{key}", out) }
    when Array
      data.first(20).each_with_index { |child, i| paths(child, "#{prefix}[#{i}]", out) }
    else
      out << [prefix, data] if prefix.present?
    end

    out.first(300)
  end

  def fetch(url)
    uri = URI.parse(url.to_s)
    raise Error, I18n.t("values.errors.url_scheme") unless uri.is_a?(URI::HTTP) && uri.host.present?
    raise Error, I18n.t("live.blocked") unless public?(uri.hostname)
    response = Net::HTTP
      .start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 5, read_timeout: 8) do |http|
        http.request(Net::HTTP::Get.new(uri, "Accept" => "application/json", "User-Agent" => "Metable"))
      end

    raise Error, "HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)
    raise Error, I18n.t("live.too_large", mb: LIMIT / 1_000_000) if response.body.bytesize > LIMIT
    JSON.parse(response.body)
  end

  def public?(host)
    addresses = Resolv.getaddresses(host).map { IPAddr.new(it) }
    addresses.any? && addresses.none? { internal?(it) }
  rescue IPAddr::InvalidAddressError
    false
  end

  def reset!
    CACHE.clear
  end

  private

  def internal?(address)
    address = address.native if address.ipv4_mapped?
    address.private? ||
      address.loopback? ||
      address.link_local? ||
      address == IPAddr.new("0.0.0.0") ||
      address == IPAddr.new("::")
  end
end
