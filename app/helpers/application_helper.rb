module ApplicationHelper
  def nav_link(text, path, exact: false)
    active = exact ? request.path == path : request.path.start_with?(path)
    link_to(text, path, class: "tab #{"is-active" if active}", "aria-current": (active ? "page" : nil))
  end

  def format_number(value)
    return "—" if value.nil?

    FieldType::Formatter.plain(value)
  end

  def time_ago(time)
    tag.time(t("time.ago", distance: time_ago_in_words(time)), datetime: time.iso8601, title: l(time, format: :long))
  end

  def many(label) = I18n.locale == :en ? label.pluralize : label

  def locale_options = Site::LOCALES.map { |code, meta| ["#{meta[:flag]} #{meta[:name]}", code] }

  def time_zone_options
    ActiveSupport::TimeZone
      .all
      .map { |zone| ["(GMT#{zone.formatted_offset}) #{zone.name}", zone.tzinfo.name] }
      .uniq(&:last)
  end

  def currency_options = FieldType::CURRENCIES.map { |code, symbol| ["#{code} #{symbol.strip}", code] }

  def accent_style
    hex = Site.accent
    r, g, b = hex[1..].scan(/../).map(&:hex)
    ink = ((0.2126 * r) + (0.7152 * g) + (0.0722 * b)) / 255 > 0.6 ? "#18181b" : "#ffffff"
    "--color-accent:#{hex};--color-accent-ink:#{ink}"
  end

  def page_title(title = nil)
    content_for(:title, title) if title
    content_for?(:title) ? safe_join([content_for(:title), Site.name], " · ") : Site.name
  end
end
