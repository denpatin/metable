require "test_helper"

class SiteFlowTest < ActionDispatch::IntegrationTest
  test "setup records the workspace name and logo" do
    User.delete_all
    logo = Rack::Test::UploadedFile.new(
      StringIO.new("<svg xmlns='http://www.w3.org/2000/svg'/>"),
      "image/svg+xml",
      original_filename: "logo.svg"
    )
    post(
      setup_path,
      params: {
        user: {name: "Ada", email_address: "ada@example.com", password: "longenough"},
        site: {name: "City Library", logo: logo}
      }
    )
    assert_redirected_to studio_root_path
    assert_equal "City Library", Site.name
    assert_match %r{\Adata:image/svg\+xml;base64,}, Site.logo
    follow_redirect!
    assert_select "header img[src^='/logo?v=']"
    assert_select "title", text: /City Library/
    get logo_path
    assert_response :success
    assert_equal "image/svg+xml", response.media_type
    assert_match "max-age=31556952", response.headers["cache-control"]
  end

  test "managers brand the site and shape the menu" do
    sign_in_as users(:manager)
    get logo_path
    assert_response :not_found
    hidden = Page.create!(title: "Hidden", in_menu: false)
    shown = Page.create!(title: "Shown")
    patch studio_site_path, params: {site: {name: "Team", footer: "Open 9 to 18"}}
    assert_redirected_to studio_site_path
    assert_equal ["Team", "Open 9 to 18"], [Site.name, Site.footer]
    get studio_site_path
    assert_select "li", text: /Hidden.*Opened by buttons only/m
    get app_page_path(hidden)
    assert_response :success
    assert_select "nav a", text: "Shown"
    assert_select "nav a", text: "Hidden", count: 0
    assert_select "footer", text: "Open 9 to 18"
    patch studio_page_path(shown), params: {page: {in_menu: "0"}}
    assert_not shown.reload.in_menu?
    big = Rack::Test::UploadedFile.new(StringIO.new("x" * 400.kilobytes), "image/png", original_filename: "big.png")
    patch studio_site_path, params: {site: {logo: big}}
    follow_redirect!
    assert_select "p", text: /smaller than 300 KB/
    assert_nil Site.logo
    patch(
      studio_site_path,
      params: {
        site: {logo: Rack::Test::UploadedFile.new(StringIO.new("bytes"), "text/plain", original_filename: "x.txt")}
      }
    )
    follow_redirect!
    assert_select "p", text: /PNG, JPEG, SVG or WebP/
  end
end
