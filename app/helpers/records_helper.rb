module RecordsHelper
  def display_value(field, value)
    return "" if value.nil?

    case field.field_type
    when "reference"
      store.label_for_key(field.target_table, value).to_s
    when "url"
      link_to(value, value, class: "link", target: "_blank", rel: "noopener")
    when "email"
      mail_to(value, class: "link")
    when "phone"
      link_to(value, "tel:#{value.delete(" ()-")}", class: "link")
    when "image"
      image_tag(value, alt: "", class: "h-8 w-8 rounded object-cover")
    when "files"
      files_preview(value)
    when "color"
      safe_join(
        [
          tag.span(
            "",
            class: "mr-1 inline-block h-3 w-3 rounded-sm border border-zinc-300 align-middle",
            style: "background:#{value}"
          ),
          value
        ]
      )
    else
      FieldType.display(field.field_type, value, currency: field.currency)
    end
  end

  def plain_value(field, value)
    return "" if value.nil?
    return store.label_for_key(field.target_table, value).to_s if field.reference?
    return Array(value).join(", ") if field.multi_choice?
    return value.is_a?(BigDecimal) ? value.to_s("F") : value.to_s if value.is_a?(Numeric)
    return value.iso8601 if value.is_a?(Date) || value.is_a?(Time)

    FieldType.display(field.field_type, value, currency: field.currency)
  end

  def input_value(field, value)
    return "" if value.nil?

    case field.field_type
    when "datetime"
      value.respond_to?(:strftime) ? value.in_time_zone.strftime("%Y-%m-%dT%H:%M") : value.to_s
    when "date"
      value.respond_to?(:strftime) ? value.strftime("%Y-%m-%d") : value.to_s
    when "decimal", "money", "percent"
      value.is_a?(BigDecimal) ? value.to_s("F") : value.to_s
    else
      value.to_s
    end
  end

  def field_summary(field)
    if field.reference? && field.relation
      return t("data.summary.reference", list: many(field.relation.target_table.label))
    end

    return t("data.summary.computed", formula: field.formula_text) if field.computed?
    if field.with_choices?
      return t("data.summary.#{field.choice? ? "choice" : "multi_choice"}", list: field.choices.join(", ")).truncate(60)
    end

    return t("data.summary.money", currency: field.currency) if field.money?

    field.type_label
  end

  def reference_options(field)
    store.labels_for(field.target_table).sort_by { |_, label| label.to_s.downcase }.map { |key, label| [label, key] }
  end
end
