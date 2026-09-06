require "test_helper"

class LocaleFlowTest < ActionDispatch::IntegrationTest
  test "setup opens in the browser language and stores the chosen one" do
    User.delete_all
    get new_setup_path, headers: {"HTTP_ACCEPT_LANGUAGE" => "de-DE,de;q=0.9,en;q=0.8"}
    assert_response :success
    assert_select "html[lang=de]"
    assert_select "h1", text: "Arbeitsbereich einrichten"
    get new_setup_path(locale: "ru")
    assert_select "html[lang=ru]"
    assert_select "input[name='site[locale]'][value=ru]"
    assert_select "select[name='site[time_zone]'] option[selected][value='Europe/Moscow']"
    assert_select "select[name='site[currency]'] option[selected][value=RUB]"
    post(
      setup_path,
      params: {
        user: {name: "Ада", email_address: "ada@example.com", password: "longenough"},
        site: {name: "Клиника", locale: "ru", time_zone: "Asia/Taipei", currency: "TWD"}
      }
    )
    assert_redirected_to studio_root_path
    assert_equal %w[ru Asia/Taipei TWD], [Site.locale, Site.time_zone, Site.currency]
    follow_redirect!
    assert_select "html[lang=ru]"
    assert_select "p.alert-ok", text: /Добро пожаловать, Ада/
    assert_select "a", text: "Люди"
  end

  test "the company language applies to everyone and each person can override it" do
    Site.update(locale: "zh-TW")
    sign_in_as users(:member)
    get app_root_path
    follow_redirect! if response.redirect?
    assert_select "html[lang=zh-TW]"
    patch preference_path, params: {locale: "de"}
    assert_equal "de", users(:member).reload.locale
    get app_root_path
    follow_redirect! if response.redirect?
    assert_select "html[lang=de]"
    patch preference_path, params: {locale: ""}
    assert_nil users(:member).reload.locale
    patch preference_path, params: {locale: "xx"}
    assert_nil users(:member).reload.locale
  end

  test "managers change language, time zone, currency and accent under company" do
    sign_in_as users(:manager)
    patch(
      studio_site_path,
      params: {site: {locale: "de", time_zone: "Europe/Berlin", currency: "EUR", accent: "#0F766E"}}
    )
    assert_redirected_to studio_site_path
    assert_equal %w[de Europe/Berlin EUR #0f766e], [Site.locale, Site.time_zone, Site.currency, Site.accent]
    follow_redirect!
    assert_select "html[lang=de]"
    assert_select "body[style*='--color-accent:#0f766e']"
    assert_select "input[type=radio][name='site[locale]'][value=de][checked]"
    patch studio_site_path, params: {site: {time_zone: "Nowhere/Town", currency: "XXX", accent: "red"}}
    assert_equal %w[Europe/Berlin EUR #0f766e], [Site.time_zone, Site.currency, Site.accent]
    field = MetaField.create!(meta_table: MetaTable.create!(label: "Deal"), label: "Amount", field_type: "money")
    assert_equal "EUR", field.currency
  end

  test "every studio and app screen renders in every language" do
    authors, books = build_library
    seed_library(Store::Eav.new, authors, books)
    page = Page.create!(title: "Catalog")
    page.widgets.create!(kind: "table", meta_table: books, x: 0, y: 0, w: 12, h: 10)
    page.widgets.create!(kind: "form", meta_table: books, x: 12, y: 0, w: 8, h: 10)
    page
      .widgets
      .create!(
        kind: "chart",
        meta_table: books,
        x: 0,
        y: 10,
        w: 12,
        h: 10,
        settings: {"group_field_id" => field(books, "genre").id}
      )
    sign_in_as users(:manager)
    Site::LOCALES.each_key do |locale|
      Site.update(locale: locale)
      [
        studio_entities_path(entity: books.id),
        studio_entity_records_path(books),
        history_studio_entity_record_path(books, 1),
        studio_pages_path,
        builder_studio_page_path(page, widget: page.widgets.first.id),
        studio_site_path,
        studio_users_path,
        new_studio_user_path,
        studio_activities_path,
        studio_database_path,
        app_page_path(page)
      ].each do |path|
        get path
        assert_response :success, "#{locale} #{path}"
        assert_select "html[lang=#{locale}]"
        assert_no_match(/translation missing/, response.body, "#{locale} #{path}")
      end
    end
  end
end
