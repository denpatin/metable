class MetaValue < ApplicationRecord
  WHOLE = "^\\s*[+-]?[0-9]+\\s*$".freeze
  FRACTION = "^\\s*[+-]?[0-9 ]*[0-9]([.,][0-9]+)?\\s*$".freeze

  belongs_to :meta_record
  belongs_to :meta_field

  def self.row(record_id, field, value)
    number = value if field.numbered? && value.is_a?(Numeric)
    {
      meta_record_id: record_id,
      meta_field_id: field.id,
      value: FieldType.serialize(field.field_type, value),
      number: number
    }
  end

  def self.renumber(field)
    scope = where(meta_field_id: field.id)
    return scope.update_all(number: nil) unless field.numbered?

    pattern = field.whole? ? WHOLE : FRACTION
    cast = "CASE WHEN value ~ ? THEN replace(replace(value, ' ', ''), ',', '.')::numeric END"
    scope.update_all(sanitize_sql_array(["number = #{cast}", pattern]))
  end
end
