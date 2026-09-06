ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "minitest/mock"

require_relative "test_helpers/session_test_helper"
require_relative "test_helpers/catalog_test_helper"

module ActiveSupport
  class TestCase
    include CatalogTestHelper
    fixtures :all

    teardown { Store.reset! }
  end
end
