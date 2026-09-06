class Activity < ApplicationRecord
  ACTIONS = %w[create update destroy restore apply revert].freeze
  SUBJECTS = %w[record entity parameter page widget database].freeze
  PERIODS = %w[day week month all].freeze

  belongs_to :user, optional: true
  belongs_to :meta_table, optional: true

  serialize :diff, coder: JSON

  validates :action, inclusion: {in: ACTIONS}
  validates :subject, inclusion: {in: SUBJECTS}

  scope :recent, -> { order(created_at: :desc, id: :desc) }
  scope :for_record, -> (table, key) { where(meta_table_id: table.id, record_key: key) }
  scope(
    :in_period,
    -> (period) {
      case period
      when "day"
        where(created_at: Time.current.beginning_of_day..)
      when "week"
        where(created_at: 7.days.ago.beginning_of_day..)
      when "month"
        where(created_at: 30.days.ago.beginning_of_day..)
      else
        all
      end
    }
  )

  scope(
    :journal,
    -> (table: nil, action: nil, period: nil) {
      scope = where(subject: "record")
      scope = scope.where(meta_table_id: table.id) if table
      scope = scope.where(action: action) if action
      scope = scope.where(created_at: period.times) if period
      scope
    }
  )

  def self.created_keys(table, user_id)
    where(action: "create", subject: "record", meta_table_id: table.id, user_id: user_id).select(:record_key)
  end

  def self.warm_labels(activities, store)
    activities.group_by(&:meta_table).each do |table, list|
      next if table.nil?
      table.reference_fields.each do |field|
        keys = list.flat_map { |activity| Array(activity.diff&.dig(field.name)) }.compact.map(&:to_i)
        store.warm_labels(field.target_table, keys)
      end
    end

    activities
  end

  def self.per_day(scope)
    scope.group(Arel.sql("date(activities.created_at)")).count.to_h { |day, n| [day.to_date, n] }
  end

  def self.per_user(scope, limit: 8)
    counts = scope.where.not(user_id: nil).group(:user_id).count.sort_by { |_, n| -n }.first(limit)
    names = User.where(id: counts.map(&:first)).index_by(&:id)
    counts.map { |id, n| [names[id]&.name || I18n.t("activity.deleted_user"), n] }
  end

  def self.log!(action, subject, label:, table: nil, key: nil, diff: nil)
    create!(
      user: Current.user,
      action: action,
      subject: subject,
      label: label,
      meta_table: table,
      record_key: key,
      diff: diff.presence
    )
  end

  def self.action_label(action) = I18n.t("activity.actions.#{action}")

  def self.subject_label(subject) = I18n.t("activity.subjects.#{subject}")

  def self.period_label(period) = I18n.t("activity.periods.#{period}")

  def record? = subject == "record"

  def undoable? = record? && %w[update destroy].include?(action) && meta_table.present?

  def before = (diff || {}).transform_values(&:first)

  def after = (diff || {}).transform_values(&:last)

  def undo(store)
    case action
    when "update"
      store.revert(meta_table, record_key, before)
    when "destroy"
      store.restore(meta_table, record_key, before)
    else
      Store::Result.failure(:not_undoable)
    end
  end
end
