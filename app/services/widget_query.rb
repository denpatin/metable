class WidgetQuery
  attr_reader :widget, :period

  def initialize(widget, store:, period:, user: Current.user)
    @widget = widget
    @store = store
    @period = period
    @user = user
  end

  def value = cached(:value) { aggregate(filters) }

  def previous
    return nil unless period && widget.compare?

    cached(:previous) { aggregate(widget.query(period.previous, @user)) }
  end

  def summary
    rows = widget.kind == "pivot" ? widget.row_field : widget.group_field
    return nil if rows.nil?

    cols = widget.kind == "pivot" ? widget.col_field : widget.series_field
    cached(:summary) do
      @store.summarize(
        table,
        rows,
        cols,
        widget.aggregate,
        widget.aggregate_field,
        filters: filters,
        bucket: widget.bucket,
        limit: widget.limit
      )
    end
  end

  def records(page: nil, search: nil)
    @store.list(table, page: page, per: widget.per_page, filters: filters, sort: widget.sort, search: search)
  end

  def activities
    list = widget.journal(period).includes(:user, :meta_table).recent.limit(widget.limit).to_a
    list.group_by(&:meta_table).each { |t, items| @store.warm_labels(t, items.map(&:record_key)) if t }
    list
  end

  def people = Activity.per_user(widget.journal(period))

  def per_day
    scope = widget.journal(period)
    scope = scope.where(created_at: 29.days.ago.beginning_of_day..) unless period
    counts = Activity.per_day(scope)
    days = period && period.days <= 92 ? period.dates.to_a : counts.keys.sort.last(31)
    days = ((Date.current - 29)..Date.current).to_a if days.empty?
    days.map { |day| [day, counts[day] || 0] }
  end

  def live
    url = widget.setting("url")
    ExternalSource.read(url, ttl: widget.refresh.positive? ? widget.refresh : 60) if url.present?
  end

  private

  def aggregate(filters) = @store.aggregate(table, widget.aggregate, widget.aggregate_field, filters: filters)

  def cached(part, &)
    scope = [Tenant.current.schema, Activity.latest_id, widget.cache_key_with_version, part]
    context = [period&.from, period&.to, I18n.locale, Time.zone.name, Date.current, (@user&.id if widget.only_mine?)]
    Rails.cache.fetch(["widget", *scope, *context], expires_in: 5.minutes, &)
  end

  def table = widget.meta_table

  def filters = widget.query(period, @user)
end
