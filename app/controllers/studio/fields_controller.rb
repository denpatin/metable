module Studio
  class FieldsController < BaseController
    before_action :set_table

    def create
      field = @table.fields.build(field_params)
      persist(field, notice: t("flash.added", name: field.label)) { studio_entities_path(entity: @table.id) }
    end

    def update
      field = @table.fields.find(params.expect(:id))
      field.assign_attributes(field_params)
      persist(field, notice: t("flash.saved")) { studio_entities_path(entity: @table.id) }
    end

    def destroy
      field = @table.fields.find(params.expect(:id))
      field.destroy!
      redirect_to(studio_entities_path(entity: @table.id), notice: t("flash.removed", name: field.label))
    end

    def move
      Positioning.move(@table.fields.to_a, params[:id], params[:direction])
      redirect_to(studio_entities_path(entity: @table.id))
    end

    private

    def set_table = @table = MetaTable.find(params.expect(:entity_id))

    def field_params
      params.expect(
        meta_field: %i[
          label
          name
          field_type
          required
          choices_text
          target_table_id
          formula_left
          formula_op
          formula_right
          formula_constant
          currency
        ]
      )
    end
  end
end
