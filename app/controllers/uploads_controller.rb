class UploadsController < ApplicationController
  def create
    field = MetaField.find_by!(id: params.expect(:field_id), field_type: "files")
    entry = Uploads.store(params[:file], field: field)
    render(partial: "shared/file_chip", locals: {entry: entry, name: "record[#{field.name}][]"}, status: :created)
  rescue Uploads::Rejected => e
    render(plain: e.message, status: :unprocessable_content)
  end
end
