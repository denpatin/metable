class ActivityReport
  PER = 50

  attr_reader :period, :page

  def initialize(params)
    @period = Activity::PERIODS.include?(params[:period]) ? params[:period] : "week"
    @page = [params[:page].to_i, 1].max
    @params = params
  end

  def scope
    @scope ||= begin
      scope = Activity.in_period(period)
      scope = scope.where(user_id: @params[:user_id]) if @params[:user_id].present?
      scope = scope.where(meta_table_id: @params[:entity_id]) if @params[:entity_id].present?
      scope = scope.where(subject: @params[:subject]) if Activity::SUBJECTS.include?(@params[:subject])
      scope = scope.where(action: @params[:act]) if Activity::ACTIONS.include?(@params[:act])
      scope
    end
  end

  def total = @total ||= scope.count

  def pages = [(total.to_f / PER).ceil, 1].max

  def activities = scope.includes(:user, meta_table: :fields).recent.offset((page - 1) * PER).limit(PER).to_a

  def by_day
    scope.group(Arel.sql("date(activities.created_at)")).count.map { |day, n| [day.to_date, n] }.sort.last(30)
  end

  def by_user(users)
    names = users.index_by(&:id)
    top(scope.where.not(user_id: nil).group(:user_id)) { |id| names[id]&.name || I18n.t("activity.deleted_user") }
  end

  def by_table(tables)
    labels = tables.index_by(&:id)
    top(scope.where(subject: "record").where.not(meta_table_id: nil).group(:meta_table_id)) { |id|
      labels[id]&.label || I18n.t("activity.deleted")
    }
  end

  private

  def top(grouped)
    grouped.count.sort_by { |_, n| -n }.first(8).map { |id, n| [yield(id), n] }
  end
end
