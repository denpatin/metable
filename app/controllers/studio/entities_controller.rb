module Studio
  class EntitiesController < BaseController
    def index
      @tables = MetaTable.includes(fields: {relation: :target_table}).order(:label).to_a
      @counts = @tables.to_h { |table| [table.id, store.count(table)] }
      @selected = @tables.find { |t| t.id == params[:entity].to_i }
      @new_field = MetaField.new(field_type: "text") if @selected
    end

    def create
      table = MetaTable.new(table_params)
      persist(table, notice: t("flash.added", name: table.label), on_failure: studio_entities_path) {
        studio_entities_path(entity: table.id)
      }
    end

    def update
      table = MetaTable.find(params[:id])
      table.assign_attributes(table_params)
      persist(table, notice: t("flash.saved")) { studio_entities_path(entity: table.id) }
    end

    def destroy
      table = MetaTable.find(params[:id])
      table.destroy!
      redirect_to(studio_entities_path, notice: t("flash.removed", name: table.label))
    end

    def overview
      page = Overview.build(MetaTable.find(params[:id]))
      redirect_to(builder_studio_page_path(page), notice: t("flash.overview_built"))
    end

    private

    def table_params = params.expect(meta_table: [:label])
  end
end
