require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_view/railtie"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups(assets: %w[development test]))

require_relative "../lib/tenant_selector"

module Metable
  class Application < Rails::Application
    config.load_defaults 8.1
    config.autoload_lib(ignore: %w[active_storage assets tasks tenant_selector.rb])
    Rails.autoloaders.main.do_not_eager_load(root.join("lib/demo"))
    config.action_view.preload_links_header = false
    config.i18n.available_locales = %i[en ru zh-TW de]
    config.i18n.default_locale = :en
    config.i18n.fallbacks = [:en]
    config.x.project_pools = ENV.fetch("METABLE_PROJECT_POOLS", 6).to_i
    config.x.signup = ENV.fetch("METABLE_SIGNUP", "open")
    config.middleware.use(TenantSelector)
    config.x.files = "storage/files"
    config.x.backups = Rails.root.join("storage/backups")
    config.active_storage.resolve_model_to_route = :rails_storage_proxy
  end
end
