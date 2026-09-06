module Studio
  class PagesController < BaseController
    before_action :set_page, except: %i[index create]

    def index
      @pages = Page.ordered.includes(:widgets)
      @new_page = Page.new
    end

    def create
      page = Page.new(page_params)
      persist(page, notice: t("flash.created", name: page.title), on_failure: studio_pages_path) {
        builder_studio_page_path(page)
      }
    end

    def update
      @page.assign_attributes(page_params)
      persist(@page, notice: t("flash.saved")) { back_or(studio_pages_path) }
    end

    def destroy
      @page.destroy!
      redirect_to(studio_pages_path, notice: t("flash.deleted", name: @page.title))
    end

    def move
      Positioning.move(Page.ordered.to_a, @page.id, params[:direction])
      redirect_to(studio_pages_path)
    end

    def builder
      @tables = MetaTable.includes(:fields).order(:id).to_a
      @widgets = @page.widgets.includes(meta_table: :fields).to_a
      @selected = @widgets.find { |w| w.id == params[:widget].to_i }
    end

    def layout
      Widget.transaction do
        params.expect(widgets: [%i[id x y w h]]).each do |item|
          widget = @page.widgets.find(item[:id])
          widget.update!(x: item[:x].to_i, y: item[:y].to_i, w: item[:w].to_i, h: item[:h].to_i)
        end
      end

      head(:no_content)
    end

    private

    def set_page = @page = Page.find_by!(slug: params[:id])

    def back_or(fallback) = url_from(request.referer) || fallback

    def page_params = params.expect(page: %i[title slug visibility in_menu period])
  end
end
