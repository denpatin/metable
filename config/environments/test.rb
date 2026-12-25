require "prosopite/middleware/rack"

Rails.application.configure do
  config.enable_reloading = false

  config.x.files = "tmp/storage"

  config.eager_load = ENV["CI"].present?

  config.public_file_server.headers = {"cache-control" => "public, max-age=3600"}

  config.consider_all_requests_local = true
  config.cache_store = :null_store
  config.active_storage.service = :test
  config.active_job.queue_adapter = :test

  config.action_dispatch.show_exceptions = :rescuable

  config.action_controller.allow_forgery_protection = false

  config.middleware.use(Prosopite::Middleware::Rack)

  config.active_support.deprecation = :raise

  config.active_record.verify_foreign_keys_for_fixtures = false

  config.action_controller.raise_on_missing_callback_actions = true

  config.i18n.raise_on_missing_translations = true
end
