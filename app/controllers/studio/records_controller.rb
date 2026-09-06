module Studio
  class RecordsController < BaseController
    include RecordForms

    before_action :set_table

    def index
      respond_to do |format|
        format.html { @page = store.list(@table, page: params[:page], per: 25, search: params[:q]) }
        format.csv { send_data(csv, filename: "#{@table.name}-#{Date.current.iso8601}.csv", type: "text/csv") }
      end
    end

    def new
      blank_form
    end

    def create
      result = store.create(@table, record_params)
      if result.ok?
        redirect_to(studio_entity_records_path(@table), notice: t("flash.record_saved", name: @table.label))
      else
        form_with_errors(record_params, result.errors)
        render(:new, status: :unprocessable_entity)
      end
    end

    def edit
      form_for_row(find_row!(@table, params[:id]))
    end

    def update
      @row = find_row!(@table, params[:id])
      result = store.update(@table, @row.key, record_params)
      if result.ok?
        redirect_to(studio_entity_records_path(@table), notice: t("flash.saved"))
      else
        form_with_errors(@row.values.merge(record_params), result.errors)
        render(:edit, status: :unprocessable_entity)
      end
    end

    def destroy
      store.destroy(@table, params[:id])
      redirect_to(studio_entity_records_path(@table), notice: t("flash.record_deleted"))
    end

    def history
      @key = params[:id].to_i
      @row = store.find(@table, @key)
      @activities = Activity.for_record(@table, @key).includes(:user, meta_table: :fields).recent.to_a
      Activity.warm_labels(@activities, store)
    end

    private

    def set_table
      @table = MetaTable.find(params[:entity_id])
      @fields = @table.fields.to_a
    end

    def csv
      CSV.generate do |out|
        out << ["#", *@fields.map(&:label), t("records.created_at"), t("records.updated_at")]
        store.each_row(@table) do |row|
          out <<
            [
              row.key,
              *@fields.map { |f| helpers.plain_value(f, row.value_of(f)) },
              row.created_at&.iso8601,
              row.updated_at&.iso8601
            ]
        end
      end
    end
  end
end
