ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "minitest/mock"
require "tmpdir"

require_relative "test_helpers/tenant_test_helper"
require_relative "test_helpers/session_test_helper"
require_relative "test_helpers/catalog_test_helper"

module ActiveSupport
  class TestCase
    include CatalogTestHelper
    include TenantTestHelper

    fixtures :all

    setup do
      project_id = TenantTestHelper.tenant.project_id
      User.ids.each { |id| Membership.find_or_create_by!(user_id: id, project_id: project_id) }
    end

    setup { Rails.configuration.x.backups = Pathname(Dir.mktmpdir("metable-backups")) }

    teardown do
      FileUtils.rm_rf(Backup.dir)
      Store.reset!
    end
  end
end
