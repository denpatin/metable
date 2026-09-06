threads_count = ENV.fetch("RAILS_MAX_THREADS", 3)
threads(threads_count, threads_count)

port(ENV.fetch("PORT", 3000))

if ENV["WEB_CONCURRENCY"].to_i.positive?
  workers(ENV["WEB_CONCURRENCY"].to_i)
  preload_app!
end

plugin(:tmp_restart)

pidfile(ENV["PIDFILE"]) if ENV["PIDFILE"]
