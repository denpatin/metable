class Switch < ApplicationRecord
  HEARTBEAT = 20.seconds
  STALE = 2.minutes

  enum :direction, {apply: "apply", revert: "revert"}, validate: true
  enum(
    :status,
    {queued: "queued", running: "running", done: "done", failed: "failed", interrupted: "interrupted"},
    validate: true
  )

  scope :unfinished, -> { where(status: %w[queued running]) }
  scope :active, -> { unfinished.where(updated_at: STALE.ago..) }

  def self.start(direction, user:, force: false)
    switch = DataMode.hold do
      mark_interrupted
      create!(direction: direction) unless active.exists?
    end

    SwitchJob.perform_later(switch.id, user.id, force) if switch
    switch
  end

  def self.latest
    mark_interrupted
    order(:id).last
  end

  def self.mark_interrupted
    unfinished.where(updated_at: ...STALE.ago).update_all(status: "interrupted", updated_at: Time.current)
  end

  def active? = (queued? || running?) && updated_at > STALE.ago

  def run(force: false)
    update!(status: "running")
    result = with_heartbeat { operation(force).on_progress { |percent| report(percent) }.call }
    finish("done", 100, summary(result))
  rescue Materializer::Blocked => e
    finish("failed", progress, e.message)
  rescue StandardError => e
    Rails.logger.error(e.full_message)
    finish("failed", progress, I18n.t("storage.flash.#{direction}_failed", message: e.message.lines.first.to_s.strip))
  end

  private

  def operation(force)
    apply? ? Materializer::Apply.new(force: force, backup: true) : Materializer::Revert.new(backup: true)
  end

  def with_heartbeat
    pool = Switch.connection_pool
    timer = Concurrent::TimerTask.execute(execution_interval: HEARTBEAT) { note(pool, {}) }
    yield
  ensure
    timer&.shutdown
  end

  def report(percent)
    return if percent <= progress

    self.progress = percent
    note(Switch.connection_pool, {progress: percent})
  end

  def note(pool, changes)
    Rails.error.handle(ActiveRecord::ActiveRecordError) do
      connection = pool.checkout
      table = Switch.arel_table
      values = changes.merge(updated_at: Time.current).map { |name, value| [table[name], value] }
      connection.update(Arel::UpdateManager.new(table).set(values).where(table[:id].eq(id)))
    ensure
      pool.checkin(connection) if connection
    end
  end

  def finish(status, progress, message)
    Switch.where(id: id).update_all(status: status, progress: progress, message: message, updated_at: Time.current)
    reload
  end

  def summary(result)
    return I18n.t("storage.flash.reverted") if revert?

    cleared = I18n.t("storage.flash.cleared", count: result.dangling.size) if result.dangling.any?
    I18n.t("storage.flash.applied", count: MetaTable.count, cleared: cleared)
  end
end
