module App
  class PagesController < ApplicationController
    include RendersPages

    def index
      page = visible_pages.first
      page ? redirect_to(app_page_path(page)) : render(:empty)
    end

    def show
      prepare_page(find_visible_page!(params[:slug]))
    end
  end
end
