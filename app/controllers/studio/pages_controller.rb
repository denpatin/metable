module Studio
  class PagesController < BaseController
    include RendersPages

    before_action :set_page, except: %i[index create]

    def index
      @pages = Page.ordered.includes(:widgets)
      @new_page = Page.new
    end

    def create
      page = Page.new(page_params)
      persist(page, notice: t("flash.created", name: page.title), on_failure: studio_pages_path) do
        builder_studio_page_path(page)
      end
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
      @widgets = with_link_pages(@page.widgets.includes({meta_table: :fields}, image_attachment: :blob).to_a)
      @selected = @widgets.find { |w| w.id == params[:widget].to_i }
    end

    def layout
      places = params.expect(widgets: [%i[id x y w h]]).index_by { |place| place[:id].to_i }
      Widget.transaction do
        @page.widgets.find(places.keys).each { |widget| widget.update!(places[widget.id].except(:id)) }
      end

      head(:no_content)
    end

    private

    def set_page = @page = Page.find_by!(slug: params.expect(:id))

    def back_or(fallback) = url_from(request.referer) || fallback

    def page_params = params.expect(page: %i[title slug visibility in_menu period])
  end
end
