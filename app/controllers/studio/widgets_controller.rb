module Studio
  class WidgetsController < BaseController
    before_action :set_page

    def create
      widget = @page.widgets.build(kind: params[:kind], meta_table: MetaTable.order(:id).first, **placement)
      widget.meta_table = nil unless widget.bound?
      persist(widget, notice: t("flash.added", name: widget.kind_label), on_failure: builder_studio_page_path(@page)) {
        builder_studio_page_path(@page, widget: widget.id)
      }
    end

    def update
      widget = @page.widgets.find(params[:id])
      if widget.bound? && params.dig(:widget, :meta_table_id).present?
        widget.meta_table_id = params.dig(:widget, :meta_table_id)
      elsif widget.journal? && params[:widget].respond_to?(:key?) && params[:widget].key?(:meta_table_id)
        widget.meta_table_id = params.dig(:widget, :meta_table_id).presence
      end

      widget.settings = settings_params
      attach_picture(widget)
      persist(widget, notice: t("flash.saved")) { builder_studio_page_path(@page, widget: widget.id) }
    rescue Uploads::Rejected => e
      redirect_to(builder_studio_page_path(@page, widget: widget.id), alert: e.message)
    end

    def destroy
      widget = @page.widgets.find(params[:id])
      widget.destroy!
      redirect_to(builder_studio_page_path(@page), notice: t("flash.removed", name: widget.kind_label))
    end

    private

    def set_page = @page = Page.find_by!(slug: params[:page_id])

    def attach_picture(widget)
      return unless widget.kind == "image"
      widget.image.purge_later if params.dig(:widget, :remove_image) == "1" && widget.image.attached?
      upload = params.dig(:widget, :image)
      return if upload.nil?
      type = Uploads.check!(upload, types: Uploads::IMAGE_TYPES)
      widget.image.attach(io: upload.tempfile, filename: upload.original_filename, content_type: type, identify: false)
    end

    def placement
      w, h = Widget::SIZES.fetch(params[:kind], [8, 4])
      return {x: 0, y: @page.widgets.map { |i| i.y + i.h }.max || 0, w: w, h: h} if params[:x].blank?
      {
        x: params[:x].to_i.clamp(0, Widget::COLUMNS - 1),
        y: [params[:y].to_i, 0].max,
        w: params[:w].to_i.clamp(1, Widget::COLUMNS),
        h: [params[:h].to_i, 1].max
      }
    end

    def settings_params
      raw = params
        .fetch(:settings, {})
        .permit(
          :title,
          :body,
          :aggregate,
          :field_id,
          :per_page,
          :sort_field_id,
          :sort_dir,
          :can_create,
          :can_edit,
          :can_delete,
          :search,
          :submit_label,
          :success_message,
          :chart_type,
          :group_field_id,
          :bucket,
          :limit,
          :refresh,
          :url,
          :path,
          :fit,
          :page_slug,
          :href,
          :frame,
          :row_field_id,
          :col_field_id,
          :series_field_id,
          :date_field_id,
          :compare,
          :only_mine,
          :action,
          field_ids: [],
          filters: [%i[field_id op value preset]]
        )
        .to_h
      raw["filters"] = Array(raw["filters"])
        .select { |f| f["field_id"].present? && f["op"].present? }
        .map { |f| (f["op"] == "within" ? f.merge("value" => f["preset"]) : f).except("preset") }
      raw["field_ids"] = Array(raw["field_ids"]).reject(&:blank?)
      raw
    end
  end
end
