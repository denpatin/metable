require "net/http"
require "resolv"

module ExternalSource
  extend self

  class Error < StandardError
  end

  LIMIT = 1_000_000
  RESERVED = %w[
    0.0.0.0/8
    100.64.0.0/10
    192.0.0.0/24
    198.18.0.0/15
    224.0.0.0/3
    ::/128
    64:ff9b::/96
    ff00::/8
  ]
    .map { IPAddr.new(it) }
    .freeze
  CACHE = ActiveSupport::Cache::MemoryStore.new(size: 8.megabytes)
  Result = Data.define(:data, :error) do
    def initialize(data: nil, error: nil) = super

    def ok? = error.nil?
  end

  def read(url, ttl: 60)
    CACHE.fetch(url.to_s, expires_in: ttl.to_i.seconds) { Result.new(data: fetch(url)) }
  rescue Error, SocketError, IOError, SystemCallError, Timeout::Error, JSON::ParserError, OpenSSL::SSL::SSLError => e
    Result.new(error: e.message.lines.first.to_s.strip).tap do |result|
      CACHE.write(url.to_s, result, expires_in: [ttl, 15].min.seconds)
    end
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

    address = public_address(uri.hostname) || raise(Error, I18n.t("live.blocked"))
    http = Net::HTTP.new(uri.hostname, uri.port)
    http.ipaddr = address.to_s
    http.use_ssl = uri.scheme == "https"
    http.open_timeout = 5
    http.read_timeout = 8
    JSON.parse(http.start { download(it, uri) })
  end

  def public_address(host)
    addresses = Resolv.getaddresses(host).map { IPAddr.new(it) }
    addresses.first if addresses.none? { internal?(it) }
  rescue IPAddr::InvalidAddressError
    nil
  end

  def reset!
    CACHE.clear
  end

  private

  def download(http, uri)
    request = Net::HTTP::Get.new(uri, "Accept" => "application/json", "User-Agent" => "Metable")
    body = +""
    http.request(request) do |response|
      raise Error, "HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

      response.read_body do |chunk|
        body << chunk
        raise Error, I18n.t("live.too_large", mb: LIMIT / 1_000_000) if body.bytesize > LIMIT
      end
    end

    body
  end

  def internal?(address)
    address = address.native
    address.private? || address.loopback? || address.link_local? || RESERVED.any? { it.include?(address) }
  end
end
