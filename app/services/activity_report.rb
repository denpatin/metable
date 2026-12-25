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

  def by_day = Activity.per_day(scope).to_a.last(30)

  def by_user = Activity.per_user(scope)

  def by_table(tables)
    labels = tables.index_by(&:id)
    counts = scope.where(subject: "record").where.not(meta_table_id: nil).group(:meta_table_id).count
    counts.sort_by { |_, n| -n }.first(8).map { |id, n| [labels[id]&.label || I18n.t("activity.deleted"), n] }
  end
end
