require "application_system_test_case"

class FilesTest < ApplicationSystemTestCase
  setup do
    @table = MetaTable.create!(label: "Contract")
    MetaField.create!(meta_table: @table, label: "Name", field_type: "text", required: true)
    MetaField.create!(meta_table: @table, label: "Scans", field_type: "files")
    sign_in_through_form users(:manager)
  end

  test "attaching files while filling a record" do
    visit new_studio_entity_record_path(@table)
    fill_in "record[name]", with: "Lease"
    attach_file "record_scans", file_fixture("photo.png").to_s, make_visible: true
    assert_selector "li.file-chip", text: "photo.png"
    attach_file "record_scans", file_fixture("scan.pdf").to_s, make_visible: true
    assert_selector "li.file-chip", text: "scan.pdf"
    within("li.file-chip", text: "scan.pdf") { find("button[title=Remove]").click }
    assert_no_selector "li.file-chip", text: "scan.pdf"
    click_button "Create"
    assert_selector "td img[src*='/rails/active_storage/representations/']"
    assert_equal ["photo.png"], Store::Eav.new.list(@table).rows.first["scans"].map { |f| f["name"] }
  end
end
