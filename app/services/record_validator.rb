class RecordValidator
  def initialize(table, attrs, store:, only: nil)
    @table = table
    @attrs = attrs.to_h.transform_keys(&:to_s)
    @store = store
    @only = only
  end

  def call
    typed = {}
    errors = {}
    fields = @table.fields.select(&:stored?)
    fields = fields.select { |f| @only.include?(f.name) } if @only
    fields.each do |field|
      begin
        value = FieldType.cast(field.field_type, @attrs[field.name])
      rescue FieldType::CastError => e
        errors[field.name] = e.message
        next
      end

      problem = problem_with(field, value)
      if problem
        errors[field.name] = I18n.t("values.errors.#{problem}")
      else
        typed[field.name] = value
      end
    end

    [typed, errors]
  end

  private

  def problem_with(field, value)
    if value.nil?
      :required if field.required
    elsif field.choice? && !field.choices.include?(value)
      :not_a_choice
    elsif field.multi_choice? && (value - field.choices).any?
      :not_in_list
    elsif field.reference? && @store.find(field.target_table, value).nil?
      :missing_record
    end
  end
end
