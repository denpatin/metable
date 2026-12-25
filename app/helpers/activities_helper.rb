module ActivitiesHelper
  def activity_sentence(activity)
    what = case activity.subject
    when "record"
      "#{activity.label} ##{activity.record_key}"
    when "database"
      "(#{activity.label})"
    else
      activity.label
    end

    t(
      "activity.sentence",
      who: activity.user&.name || t("activity.system"),
      action: Activity.action_label(activity.action),
      subject: t("activity.subject_in_sentence.#{activity.subject}"),
      what: what
    )
      .squish
  end

  def activity_diff(activity)
    fields = activity.meta_table&.fields&.index_by(&:name) || {}
    (activity.diff || {}).map do |name, (before, after)|
      field = fields[name]
      [field&.label || name.humanize, diff_value(field, before), diff_value(field, after)]
    end
  end

  def diff_value(field, raw)
    return "∅" if raw.nil?
    return raw.to_json.truncate(80) unless raw.is_a?(String)
    return raw.truncate(80) if field.nil?

    value = FieldType.cast(field.field_type, raw)
    text = if field.reference?
      store.label_for_key(field.target_table, value).to_s
    else
      FieldType.display(field.field_type, value, currency: field.currency)
    end

    text.truncate(80)
  rescue FieldType::CastError
    raw.truncate(80)
  end
end
