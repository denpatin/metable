module Store
  OPERATORS = %w[eq ne contains gt lt empty present within].freeze
  OTHER = :other

  def self.operator_label(op) = I18n.t("filters.operators.#{op}")

  def self.operator_options = OPERATORS.map { |op| [operator_label(op), op] }

  class Added
    def id = "added"

    def name = "created_at"

    def column_name = "created_at"

    def field_type = "datetime"

    def label = I18n.t("widgets.added")

    def dated? = true

    def groupable? = true

    def reference? = false

    def numeric? = false

    def money? = false

    def files? = false

    def stored? = true

    def computed? = false

    def target_table = nil

    def currency = nil
  end

  ADDED = Added.new.freeze

  Row = Data.define(:table, :key, :values, :created_at, :updated_at) do
    def [](name) = values[name.to_s]

    def value_of(field) = field.is_a?(Added) ? created_at : values[field.name]
  end

  Page = Data.define(:rows, :total, :page, :per) do
    def pages = [(total.to_f / per).ceil, 1].max

    def first? = page <= 1

    def last? = page >= pages
  end

  Result = Data.define(:row, :errors) do
    def self.failure(key, **args) = new(row: nil, errors: {"base" => I18n.t("records.errors.#{key}", **args)})

    def ok? = errors.empty?
  end

  Group = Data.define(:key, :label)

  Summary = Data.define(:rows, :cols, :cells, :row_totals, :col_totals, :total) do
    def self.simple(pairs)
      new(
        rows: pairs.map { |label, _| Group.new(key: label, label: label.to_s) },
        cols: [Group.new(key: nil, label: nil)],
        cells: pairs.to_h { |label, value| [[label, nil], value] },
        row_totals: pairs.to_h,
        col_totals: {nil => pairs.sum { |_, value| value.to_f }},
        total: pairs.sum { |_, value| value.to_f }
      )
    end

    def split? = !cols.first&.label.nil?
  end

  def self.current
    Current.store ||= DataMode.materialized? ? Sql.new : Eav.new
  end

  def self.reset!
    Current.store = nil
  end
end
