require "test_helper"

class ExternalSourceTest < ActiveSupport::TestCase
  setup { ExternalSource.reset! }

  test "reads values by path and lists paths" do
    data = {"rates" => {"USD" => 1.08, "list" => [{"code" => "GBP", "value" => 0.85}]}, "ok" => true}

    assert_in_delta(1.08, ExternalSource.value(data, "rates.USD"))
    assert_in_delta(0.85, ExternalSource.value(data, "rates.list[0].value"))
    assert_nil ExternalSource.value(data, "rates.list[5].value")
    assert_nil ExternalSource.value(data, "missing.path")
    assert_equal(
      [["rates.USD", 1.08], ["rates.list[0].code", "GBP"], ["rates.list[0].value", 0.85], ["ok", true]],
      ExternalSource.paths(data)
    )
  end

  test "caches successful reads and reports failures" do
    calls = 0
    ExternalSource.stub(
      :fetch,
      lambda { |_|
        calls += 1
        {"n" => calls}
      }
    ) do
      assert_equal 1, ExternalSource.read("https://example.test/a", ttl: 60).data["n"]
      assert_equal 1, ExternalSource.read("https://example.test/a", ttl: 60).data["n"]
      assert_equal 2, ExternalSource.read("https://example.test/b", ttl: 60).data["n"]
    end

    ExternalSource.stub(:fetch, -> (_) { raise ExternalSource::Error, "HTTP 500" }) do
      result = ExternalSource.read("https://example.test/c", ttl: 60)

      assert_not result.ok?
      assert_equal "HTTP 500", result.error
    end

    assert_raises(ExternalSource::Error) { ExternalSource.fetch("ftp://example.test") }
  end

  test "connects to the address it has checked and stops reading oversized answers" do
    server = TCPServer.new("127.0.0.1", 0)
    bodies = ["{\"n\":1}", "x" * (ExternalSource::LIMIT + 1)]
    serving = Thread.new do
      bodies.each do |body|
        socket = server.accept
        nil until socket.gets == "\r\n"
        socket.write("HTTP/1.1 200 OK\r\nContent-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n#{body}")
        socket.close
      rescue Errno::EPIPE, Errno::ECONNRESET
        nil
      end
    end

    url = "http://rates.example.test:#{server.addr[1]}/"
    ExternalSource.stub(:public_address, IPAddr.new("127.0.0.1")) do
      assert_equal({"n" => 1}, ExternalSource.fetch(url))
      assert_match "MB", assert_raises(ExternalSource::Error) { ExternalSource.fetch(url) }.message
    end

  ensure
    serving&.kill
    server&.close
  end

  test "refuses addresses that resolve to internal networks" do
    %w[http://localhost/x http://127.0.0.1/x http://10.1.2.3/x http://192.168.0.1/x http://\[::1\]/x http://0.0.0.0/x]
      .each do |url|
        assert_equal(
          "address must be public",
          assert_raises(ExternalSource::Error) { ExternalSource.fetch(url) }.message
        )
      end

    assert ExternalSource.public_address("93.184.216.34")
    %w[169.254.169.254 100.64.0.1 224.0.0.1 64:ff9b::7f00:1].each { assert_nil ExternalSource.public_address(it) }

    assert_nil ExternalSource.public_address("::ffff:127.0.0.1")
  end
end
