class Period < Data.define(:from, :to, :key)
  PRESETS = %w[today week month quarter year].freeze
  FILTER_PRESETS = %w[today yesterday week month quarter year last_7 last_30 last_90].freeze
  BUCKET = /\A(\d{4})(?:-(\d{2}))?(?:-(\d{2}))?\z/

  def self.label(key) = I18n.t("periods.#{key}")

  def self.options = FILTER_PRESETS.map { |key| [label(key), key] }

  def self.parse(value)
    case value
    when Period
      value
    when String, Symbol
      preset(value.to_s) || bucket(value.to_s)
    end
  end

  def self.preset(key, today = Date.current)
    case key
    when "today"
      new(from: today, to: today, key: key)
    when "yesterday"
      new(from: today - 1, to: today - 1, key: key)
    when "week"
      new(from: today.beginning_of_week, to: today.end_of_week, key: key)
    when "month"
      new(from: today.beginning_of_month, to: today.end_of_month, key: key)
    when "quarter"
      new(from: today.beginning_of_quarter, to: today.end_of_quarter, key: key)
    when "year"
      new(from: today.beginning_of_year, to: today.end_of_year, key: key)
    when "last_7"
      new(from: today - 6, to: today, key: key)
    when "last_30"
      new(from: today - 29, to: today, key: key)
    when "last_90"
      new(from: today - 89, to: today, key: key)
    end
  end

  def self.bucket(text)
    match = BUCKET.match(text)
    return nil unless match
    year, month, day = match.captures
    from = Date.new(year.to_i, (month || 1).to_i, (day || 1).to_i)
    to = day ? from : month ? from.end_of_month : from.end_of_year
    new(from: from, to: to, key: text)
  rescue Date::Error
    nil
  end

  def self.custom(from, to)
    dates = [from, to].map { |value| Date.iso8601(value.to_s) }
    new(from: dates.min, to: dates.max, key: "custom")
  rescue Date::Error
    nil
  end

  def self.from_params(params, default:)
    key = params[:period].to_s
    return custom(params[:from], params[:to]) || preset(default) if key == "custom"
    preset(PRESETS.include?(key) ? key : default)
  end

  def days = (to - from).to_i + 1

  def previous
    if calendar?(:month)
      with(from: from.prev_month, to: from.prev_month.end_of_month, key: "previous")
    elsif calendar?(:quarter)
      with(from: from.prev_quarter, to: from.prev_quarter.end_of_quarter, key: "previous")
    elsif calendar?(:year)
      with(from: from.prev_year, to: from.prev_year.end_of_year, key: "previous")
    else
      with(from: from - days, to: from - 1, key: "previous")
    end
  end

  def calendar?(unit) = from == from.public_send("beginning_of_#{unit}") && to == from.public_send("end_of_#{unit}")

  def dates = from..to

  def times = from.in_time_zone.beginning_of_day..to.in_time_zone.end_of_day

  def custom? = key == "custom"

  def bounds(field) = field.field_type == "date" ? dates : times

  def cover?(value)
    case value
    when Time
      times.cover?(value)
    when Date
      dates.cover?(value)
    else
      false
    end
  end

  def label
    return I18n.l(from, format: :long) if from == to
    return I18n.l(from, format: :month) if from.day == 1 && to == from.end_of_month
    return from.year.to_s if from == from.beginning_of_year && to == from.end_of_year
    "#{I18n.l(from)} – #{I18n.l(to)}"
  end
end
