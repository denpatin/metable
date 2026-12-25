class Widget < ApplicationRecord
  include Auditable

  KINDS = %w[text stat chart pivot table form latest people timeline live image link].freeze
  BOUND = %w[stat chart pivot table form].freeze
  JOURNAL = %w[latest people timeline].freeze
  PERIODIC = %w[stat chart pivot table].freeze
  REFRESHABLE = %w[stat chart pivot latest people timeline live].freeze
  AGGREGATES = %w[count sum avg min max].freeze
  CHART_TYPES = %w[bar line pie].freeze
  BUCKETS = %w[day month year].freeze
  FRAMES = %w[card plain].freeze
  ACTIONS = %w[all create update].freeze
  SIZES = {
    "text" => [12, 4],
    "stat" => [6, 4],
    "chart" => [12, 10],
    "pivot" => [12, 10],
    "table" => [12, 12],
    "form" => [8, 12],
    "latest" => [8, 10],
    "people" => [8, 8],
    "timeline" => [12, 6],
    "live" => [6, 4],
    "image" => [8, 8],
    "link" => [6, 3]
  }.freeze
  AUDIT_IGNORE = %w[x y w h].freeze
  COLUMNS = 24
  ROW_HEIGHT = 32

  belongs_to :page
  belongs_to :meta_table, optional: true
  has_one_attached :image

  attr_writer :link_page

  serialize :settings, coder: JSON

  validates :kind, inclusion: {in: KINDS}
  validates :x, :y, numericality: {greater_than_or_equal_to: 0}
  validates :w, :h, numericality: {greater_than: 0}
  validates :meta_table, presence: true, if: :bound?
  before_validation :default_settings

  def self.kind_label(kind) = I18n.t("widgets.kinds.#{kind}.name")

  def self.kind_hint(kind) = I18n.t("widgets.kinds.#{kind}.hint")

  def self.aggregate_label(op) = I18n.t("widgets.aggregates.#{op}")

  def self.chart_label(type) = I18n.t("widgets.chart_types.#{type}")

  def self.bucket_label(bucket) = I18n.t("widgets.buckets.#{bucket}")

  def bound? = BOUND.include?(kind)

  def journal? = JOURNAL.include?(kind)

  def periodic? = PERIODIC.include?(kind)

  def refreshable? = REFRESHABLE.include?(kind)

  def kind_label = self.class.kind_label(kind)

  def title = setting("title").presence || default_title

  def setting(key) = (settings || {})[key]

  def field_ids
    ids = Array(setting("field_ids")).map(&:to_i)
    ids.empty? ? default_field_ids : ids
  end

  def fields
    return [] unless meta_table

    by_id = meta_table.fields.index_by(&:id)
    field_ids.filter_map { |id| by_id[id] }
  end

  def filters = Array(setting("filters")).select { |f| f.is_a?(Hash) && f["field_id"].present? && f["op"].present? }

  def sort
    return nil if setting("sort_field_id").blank?

    {"field_id" => setting("sort_field_id").to_i, "dir" => setting("sort_dir") == "asc" ? "asc" : "desc"}
  end

  def per_page = [setting("per_page").to_i, 1].max.clamp(1, 200)

  def allows?(action) = setting("can_#{action}").to_s == "true"

  def aggregate = AGGREGATES.include?(setting("aggregate").to_s) ? setting("aggregate") : "count"

  def aggregate_field = field_by(setting("field_id"))&.then { |f| f.numeric? ? f : nil }

  def chart_type = CHART_TYPES.include?(setting("chart_type").to_s) ? setting("chart_type") : "bar"

  def group_field = groupable_field(setting("group_field_id"))

  def series_field = groupable_field(setting("series_field_id"))&.then { |f| f.dated? ? nil : f }

  def row_field = groupable_field(setting("row_field_id"))

  def col_field = groupable_field(setting("col_field_id"))

  def date_field
    id = setting("date_field_id").to_s
    return nil if id == "none"
    return Store::ADDED if id.blank?

    field_by(id)&.then { |f| f.dated? ? f : nil } || Store::ADDED
  end

  def compare? = setting("compare").to_s == "true"

  def only_mine? = setting("only_mine").to_s == "true"

  def journal_action = %w[create update].include?(setting("action").to_s) ? setting("action") : nil

  def bucket = BUCKETS.include?(setting("bucket").to_s) ? setting("bucket") : "month"

  def limit = setting("limit").blank? ? 12 : setting("limit").to_i.clamp(1, 50)

  def refresh = setting("refresh").to_i.clamp(0, 3600)

  def frame = FRAMES.include?(setting("frame").to_s) ? setting("frame") : "card"

  def plain? = frame == "plain"

  def link_page
    return @link_page if defined?(@link_page)

    @link_page = Page.find_by(slug: setting("page_slug"))
  end

  def drill_fields = [group_field, series_field, row_field, col_field].compact.uniq

  def query(period, user)
    list = filters.dup
    list << {"field_id" => date_field.id, "op" => "within", "value" => period} if period && date_field
    list << {"op" => "mine", "value" => user.id} if only_mine? && meta_table && user

    list
  end

  def journal(period) = Activity.journal(table: meta_table, action: journal_action, period: period)

  private

  def audit_subject = "widget"

  def audit_label = "#{kind_label} · #{page.title}"

  def audit_table = meta_table

  def groupable_field(id) = field_by(id)&.then { |f| f.groupable? ? f : nil }

  def field_by(id)
    return Store::ADDED if id.to_s == Store::ADDED.id

    id.present? ? meta_table&.fields&.find { |f| f.id == id.to_i } : nil
  end

  def default_field_ids
    list = kind == "form" ? meta_table.fields.select(&:stored?) : meta_table.fields
    list.map(&:id)
  end

  def default_title
    case kind
    when "text", "image"
      ""
    when "link"
      I18n.t("widgets.defaults.link")
    when "live"
      kind_label
    when *JOURNAL
      [kind_label, meta_table&.label].compact.join(" · ")
    else
      meta_table ? data_title : kind_label
    end
  end

  def data_title
    case kind
    when "stat"
      "#{meta_table.label}: #{self.class.aggregate_label(aggregate)}"
    when "chart", "pivot"
      field = kind == "chart" ? group_field : row_field
      I18n.t("widgets.defaults.chart", table: meta_table.label, field: field&.label || "…")
    else
      meta_table.label
    end
  end

  def default_settings
    self.settings ||= {}
    return unless kind == "table" && new_record?

    self.settings = {
      "per_page" => 10,
      "can_create" => "true",
      "can_edit" => "true",
      "can_delete" => "false",
      "search" => "true"
    }.merge(settings)
  end
end
