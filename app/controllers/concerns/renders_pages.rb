module RendersPages
  extend ActiveSupport::Concern

  private

  def visible_pages = Page.ordered.select { |p| p.visible_to?(Current.user) }

  def menu_pages = visible_pages.select(&:in_menu?)

  def find_visible_page!(slug)
    page = Page.find_by!(slug: slug)
    raise ActiveRecord::RecordNotFound unless page.visible_to?(Current.user)
    page
  end

  def page_widgets(page) = page
    .widgets
    .includes({meta_table: {fields: {relation: :target_table}}}, image_attachment: :blob)
    .to_a

  def page_period(page) = page.period.present? ? Period.from_params(params, default: page.period) : nil

  def prepare_page(page, form_errors: {}, form_values: {})
    @page = page
    @period = page_period(page)
    @pages = menu_pages
    @widgets = page_widgets(page)
    @form_errors = form_errors
    @form_values = form_values
  end
end
