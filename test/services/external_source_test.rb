require "test_helper"

class ExternalSourceTest < ActiveSupport::TestCase
  setup { ExternalSource.reset! }

  test "reads values by path and lists paths" do
    data = {"rates" => {"USD" => 1.08, "list" => [{"code" => "GBP", "value" => 0.85}]}, "ok" => true}
    assert_equal 1.08, ExternalSource.value(data, "rates.USD")
    assert_equal 0.85, ExternalSource.value(data, "rates.list[0].value")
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
      -> (_) {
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

  test "refuses addresses that resolve to internal networks" do
    %w[http://localhost/x http://127.0.0.1/x http://10.1.2.3/x http://192.168.0.1/x http://\[::1\]/x http://0.0.0.0/x]
      .each { |url|
        assert_equal(
          "address must be public",
          assert_raises(ExternalSource::Error) { ExternalSource.fetch(url) }.message
        )
      }
    assert ExternalSource.public?("93.184.216.34")
    assert_not ExternalSource.public?("169.254.169.254")
    assert_not ExternalSource.public?("::ffff:127.0.0.1")
  end
end
