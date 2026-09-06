module Overview
  extend self

  def build(table)
    fields = table.fields.to_a
    amount = fields.find(&:money?) || fields.find { |f| f.numeric? && f.field_type != "rating" }
    group = fields.find { |f| %w[choice reference boolean].include?(f.field_type) }
    Page.transaction do
      page = Page.create!(title: I18n.t("overview.title", name: table.label), visibility: "managers", period: "month")
      stat(page, table, 0, I18n.t("overview.total"))
      if amount
        stat(
          page,
          table,
          6,
          I18n.t("overview.sum", field: amount.label),
          "aggregate" => "sum",
          "field_id" => amount.id.to_s
        )
      end

      page
        .widgets
        .create!(
          kind: "people",
          meta_table: table,
          x: 12,
          y: 0,
          w: 12,
          h: 8,
          settings: {"title" => I18n.t("overview.people")}
        )
      chart(
        page,
        table,
        0,
        4,
        I18n.t("overview.by_month"),
        "line",
        "added",
        "bucket" => "month",
        "date_field_id" => "none"
      )
      chart(page, table, 12, 8, I18n.t("overview.by", field: group.label), "pie", group.id.to_s) if group
      top = group ? 16 : 12
      page.widgets.create!(
        kind: "latest",
        meta_table: table,
        x: 0,
        y: top,
        w: 8,
        h: 10,
        settings: {"title" => I18n.t("overview.latest"), "limit" => "10"}
      )
      page.widgets.create!(
        kind: "table",
        meta_table: table,
        x: 8,
        y: top,
        w: 16,
        h: 10,
        settings: {
          "title" => I18n.t("overview.all"),
          "per_page" => 10,
          "can_create" => "false",
          "can_delete" => "false"
        }
      )
      page
    end
  end

  private

  def stat(page, table, x, title, **extra)
    page
      .widgets
      .create!(
        kind: "stat",
        meta_table: table,
        x: x,
        y: 0,
        w: 6,
        h: 4,
        settings: {"title" => title, "compare" => "true", **extra}
      )
  end

  def chart(page, table, x, y, title, type, group, **extra)
    page.widgets.create!(
      kind: "chart",
      meta_table: table,
      x: x,
      y: y,
      w: 12,
      h: 8,
      settings: {"title" => title, "chart_type" => type, "group_field_id" => group, **extra}
    )
  end
end
