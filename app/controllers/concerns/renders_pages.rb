module RendersPages
  extend ActiveSupport::Concern

  included { helper_method :period_params, :widget_query }

  private

  def visible_pages = Page.ordered.select { |p| p.visible_to?(Current.user) }

  def menu_pages = visible_pages.select(&:in_menu?)

  def find_visible_page!(slug)
    page = Page.find_by!(slug: slug)
    raise ActiveRecord::RecordNotFound unless page.visible_to?(Current.user)

    page
  end

  def page_widgets(page)
    page.widgets.includes({meta_table: {fields: {relation: :target_table}}}, image_attachment: :blob)
  end

  def with_link_pages(widgets)
    links = widgets.select { |widget| widget.kind == "link" }
    pages = Page.where(slug: links.map { |widget| widget.setting("page_slug") }).index_by(&:slug)
    links.each { |widget| widget.link_page = pages[widget.setting("page_slug")] }
    widgets
  end

  def page_period(page) = page.period.present? ? Period.from_params(params, default: page.period) : nil

  def period_params
    return {} unless @period
    return {period: "custom", from: @period.from.iso8601, to: @period.to.iso8601} if @period.custom?

    {period: @period.key}
  end

  def widget_query(widget) = WidgetQuery.new(widget, store: store, period: @period)

  def prepare_page(page, form_errors: {}, form_values: {})
    @page = page
    @period = page_period(page)
    @pages = menu_pages
    @widgets = with_link_pages(page_widgets(page).to_a)
    @form_errors = form_errors
    @form_values = form_values
  end
end
