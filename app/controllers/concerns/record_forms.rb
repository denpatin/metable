module RecordForms
  extend ActiveSupport::Concern

  private

  def record_params(fields = @fields)
    stored = fields.select(&:stored?)
    lists = stored.select(&:list?).map { |field| {field.name => []} }
    params.fetch(:record, {}).permit(*stored.map(&:name), *lists).to_h
  end

  def find_row!(table, key) = store.find(table, key) || raise(ActiveRecord::RecordNotFound)

  def blank_form
    @values = {}
    @errors = {}
  end

  def form_for_row(row)
    @row = row
    @values = row.values
    @errors = {}
  end

  def form_with_errors(values, errors)
    @values = values
    @errors = errors
  end
end
