class Overview
  def self.build(table) = new(table).build

  def initialize(table)
    @table = table
    @fields = table.fields.to_a
  end

  def build
    Page.transaction do
      title = I18n.t("overview.title", name: @table.label)
      @page = Page.create!(title: title, visibility: "managers", period: "month")
      figures
      charts
      lists(group ? 16 : 12)
      @page
    end
  end

  private

  def amount = @fields.find(&:money?) || @fields.find { |field| field.numeric? && !field.rating? }

  def group = @fields.find { |field| field.choice? || field.reference? || field.boolean? }

  def figures
    place("stat", [0, 0, 6, 4], I18n.t("overview.total"), "compare" => "true")
    if amount
      sum = {"compare" => "true", "aggregate" => "sum", "field_id" => amount.id.to_s}
      place("stat", [6, 0, 6, 4], I18n.t("overview.sum", field: amount.label), sum)
    end

    place("people", [12, 0, 12, 8], I18n.t("overview.people"))
  end

  def charts
    months = {"chart_type" => "line", "group_field_id" => "added", "bucket" => "month", "date_field_id" => "none"}
    place("chart", [0, 4, 12, 8], I18n.t("overview.by_month"), months)
    return unless group

    shares = {"chart_type" => "pie", "group_field_id" => group.id.to_s}
    place("chart", [12, 8, 12, 8], I18n.t("overview.by", field: group.label), shares)
  end

  def lists(top)
    place("latest", [0, top, 8, 10], I18n.t("overview.latest"), "limit" => "10")
    rows = {"per_page" => 10, "can_create" => "false", "can_delete" => "false"}
    place("table", [8, top, 16, 10], I18n.t("overview.all"), rows)
  end

  def place(kind, (left, top, width, height), title, settings = {})
    @page.widgets.create!(
      kind: kind,
      meta_table: @table,
      x: left,
      y: top,
      w: width,
      h: height,
      settings: {"title" => title, **settings}
    )
  end
end
