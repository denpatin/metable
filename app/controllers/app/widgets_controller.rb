module App
  class WidgetsController < ApplicationController
    include RendersPages

    def show
      @page = find_visible_page!(params[:slug])
      @period = page_period(@page)
      @widget = page_widgets(@page).find { |w| w.id == params[:widget_id].to_i } || raise(ActiveRecord::RecordNotFound)
      @form_errors = {}
      @form_values = {}
      render(partial: "app/widgets/frame", locals: {widget: @widget}, layout: false)
    end
  end
end
