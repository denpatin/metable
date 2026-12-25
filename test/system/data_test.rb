require "application_system_test_case"

class DataTest < ApplicationSystemTestCase
  setup do
    @authors, @books = build_library
    seed_library(Store::Eav.new, @authors, @books)
    sign_in_through_form users(:manager)
  end

  test "adding a calculated detail through the pickers" do
    visit studio_entities_path(entity: @books.id)

    assert_selector "h3", text: "What you record about each Book"
    within "form[action='#{studio_entity_fields_path(@books)}']" do
      assert_no_selector "select[name='meta_field[formula_left]']", visible: :visible
      fill_in "meta_field[label]", with: "Doubled"
      select "Calculated", from: "meta_field[field_type]"
      select "Pages", from: "meta_field[formula_left]"
      select "times", from: "meta_field[formula_op]"
      fill_in "meta_field[formula_constant]", with: "2"
      click_button "Add"
    end

    assert_selector "li", text: "calculated: Pages times 2"
    assert_equal 2450, Store::Eav.new.find(@books.reload, 1)["doubled"]
    click_link "Author", match: :first

    assert_selector "li", text: "Books link here through “Author”"
  end
end
