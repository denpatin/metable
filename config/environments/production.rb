require "active_support/core_ext/integer/time"

stored_secret = Rails.root.join("storage/secret_key_base")
ENV["SECRET_KEY_BASE"] = stored_secret.read if ENV["SECRET_KEY_BASE"].blank? && stored_secret.exist?

Rails.application.configure do
  config.enable_reloading = false

  config.eager_load = true

  config.consider_all_requests_local = false

  config.action_controller.perform_caching = true

  config.cache_store = :memory_store
  config.active_storage.service = :local
  config.active_job.queue_adapter = ActiveJob::QueueAdapters::AsyncAdapter.new(max_threads: 2)

  config.public_file_server.headers = {"cache-control" => "public, max-age=#{1.year.to_i}"}

  config.assume_ssl = config.force_ssl = ENV.fetch("METABLE_SSL", "true") == "true"

  config.hosts.concat(ENV.fetch("METABLE_HOSTS", "").split(",").map(&:strip).reject(&:empty?))

  config.action_dispatch.trusted_proxies = ActionDispatch::RemoteIp::TRUSTED_PROXIES +
    ENV.fetch("METABLE_TRUSTED_PROXIES", "").split.map { IPAddr.new(it) }

  config.host_authorization = {exclude: -> (request) { request.path == "/up" }}

  config.log_tags = [:request_id]
  config.logger = ActiveSupport::TaggedLogging.logger($stdout)

  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")

  config.silence_healthcheck_path = "/up"

  config.active_support.report_deprecations = false

  config.i18n.fallbacks = true

  config.active_record.dump_schema_after_migration = false

  config.active_record.attributes_for_inspect = [:id]
end
