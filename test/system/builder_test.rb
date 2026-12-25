require "application_system_test_case"

class BuilderTest < ApplicationSystemTestCase
  setup do
    @authors, @books = build_library
    seed_library(Store::Eav.new, @authors, @books)
    @page = Page.create!(title: "Dashboard")
    @stat = @page
      .widgets
      .create!(kind: "stat", meta_table: @books, x: 0, y: 0, w: 3, h: 3, settings: {"title" => "Books"})
    @text = @page
      .widgets
      .create!(kind: "text", x: 3, y: 0, w: 3, h: 3, settings: {"title" => "Note", "body" => "Hello"})
    sign_in_through_form users(:manager)
  end

  test "moving a widget on the grid saves the layout and reopens its settings on click" do
    visit builder_studio_page_path(@page)

    assert_selector ".grid-stack-item", count: 2
    drag ".grid-stack-item[gs-id='#{@text.id}'] .grid-stack-item-content", 0, 200
    Timeout.timeout(5) { sleep 0.1 until @text.reload.y.positive? }

    assert_operator @text.y, :>, 0
    find(".grid-stack-item[gs-id='#{@stat.id}']").click

    assert_selector "aside", text: "Number"
    assert_field "settings[title]", with: "Books"
  end

  test "blocks are added by dragging them from the palette or clicking them" do
    visit builder_studio_page_path(@page)
    drag ".palette-item[data-kind=text]", 700, 400, steps: 12

    assert_selector ".grid-stack-item", count: 3
    dropped = @page.widgets.order(:id).last

    assert_equal "text", dropped.kind
    assert_operator dropped.x, :>, 0
    assert_operator dropped.y, :>, 0
    find(".palette-item[data-kind=stat]").click

    assert_selector ".grid-stack-item", count: 4
    assert_equal [4, "stat"], [@page.widgets.count, @page.widgets.order(:id).last.kind]
  end

  test "the published page shows the same layout and a refreshing stat updates without reload" do
    @stat.update!(settings: @stat.settings.merge("refresh" => "1"))
    visit app_page_path(@page)

    assert_selector "turbo-frame[data-controller=refresh]", text: "2"
    Store::Eav.new.create(@books, "title" => "Third")

    assert_selector "turbo-frame[data-controller=refresh]", text: "3", wait: 5
  end
end
