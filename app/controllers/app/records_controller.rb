module App
  class RecordsController < ApplicationController
    include RendersPages
    include RecordForms

    before_action :set_context, :authorize

    def index
      @period = page_period(@page)
      drill = Array(params[:drill]).filter_map { |f| f.permit(:field_id, :op, :value).to_h if f.respond_to?(:permit) }
      @rows = store.list(@table, page: params[:page], per: 25, filters: @widget.query(@period) + drill)
      @fields = @widget.kind == "table" ? @widget.fields : @table.fields.to_a
      @crumbs = drill.filter_map { |f| helpers.drill_label(@table, f) } + [@period&.label].compact
    end

    def new
      blank_form
    end

    def create
      result = store.create(@table, record_params)
      if result.ok?
        redirect_to(
          app_page_path(@page),
          notice: @widget.setting("success_message").presence || t("flash.record_saved", name: @table.label)
        )
      elsif @widget.kind == "form"
        prepare_page(@page, form_errors: {@widget.id => result.errors}, form_values: {@widget.id => record_params})
        render("app/pages/show", status: :unprocessable_entity)
      else
        form_with_errors(record_params, result.errors)
        render(:new, status: :unprocessable_entity)
      end
    end

    def edit
      form_for_row(find_row!(@table, params[:key]))
    end

    def update
      @row = find_row!(@table, params[:key])
      result = store.update(@table, @row.key, record_params)
      if result.ok?
        redirect_to(app_page_path(@page), notice: t("flash.saved"))
      else
        form_with_errors(@row.values.merge(record_params), result.errors)
        render(:edit, status: :unprocessable_entity)
      end
    end

    def destroy
      store.destroy(@table, params[:key])
      redirect_to(app_page_path(@page), notice: t("flash.record_deleted"))
    end

    private

    def set_context
      @page = find_visible_page!(params[:slug])
      @widget = @page.widgets.find(params[:widget_id])
      @table = @widget.meta_table || raise(ActiveRecord::RecordNotFound)
      @fields = form_fields
    end

    def authorize
      allowed = case action_name
      when "index"
        true
      when "new", "create"
        @widget.kind == "form" || @widget.allows?(:create)
      when "edit", "update"
        @widget.allows?(:edit)
      when "destroy"
        @widget.allows?(:delete)
      end

      redirect_to(app_page_path(@page), alert: t("flash.not_allowed")) unless allowed
    end

    def form_fields
      return @widget.fields if @widget.kind == "form"
      form = @page.widgets.detect { |w| w.kind == "form" && w.meta_table_id == @table.id }
      form ? form.fields : @table.stored_fields
    end
  end
end
