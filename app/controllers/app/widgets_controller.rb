module App
  class WidgetsController < ApplicationController
    include RendersPages

    def show
      @page = find_visible_page!(params[:slug])
      @period = page_period(@page)
      @widget = page_widgets(@page).find(params.expect(:widget_id))
      @form_errors = {}
      @form_values = {}
      render(partial: "app/widgets/frame", locals: {widget: @widget}, layout: false)
    end
  end
end
