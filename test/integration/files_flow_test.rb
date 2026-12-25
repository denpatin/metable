require "test_helper"

class FilesFlowTest < ActionDispatch::IntegrationTest
  setup do
    @table = MetaTable.create!(label: "Contract")
    MetaField.create!(meta_table: @table, label: "Name", field_type: "text")
    @field = MetaField.create!(meta_table: @table, label: "Scans", field_type: "files")
    sign_in_as users(:manager)
  end

  def upload(name, type) = Rack::Test::UploadedFile.new(file_fixture(name), type)

  def send_file(name, type)
    post(uploads_path, params: {field_id: @field.id, file: upload(name, type)})
    ActiveStorage::Blob.last
  end

  test "people attach files to records and see them everywhere" do
    post uploads_path, params: {field_id: @field.id, file: upload("photo.png", "image/png")}

    assert_response :created
    assert_select "li.file-chip input[name='record[scans][]']"
    photo = ActiveStorage::Blob.last
    scan = send_file("scan.pdf", "application/pdf")
    post studio_entity_records_path(@table), params: {record: {name: "Lease", scans: ["", photo.id, scan.id]}}

    assert_redirected_to studio_entity_records_path(@table)
    row = Store::Eav.new.list(@table).rows.first

    assert_equal(
      [
        {"id" => photo.id, "name" => "photo.png", "type" => "image/png", "size" => 370},
        {"id" => scan.id, "name" => "scan.pdf", "type" => "application/pdf", "size" => 218}
      ],
      row["scans"]
    )
    get studio_entity_records_path(@table)

    assert_select "td img[src*='/rails/active_storage/representations/proxy/']"
    assert_select "td span.file-ext", text: "PDF"
    thumb = css_select("td img").first["src"]
    scan_link = css_select("td a[title='scan.pdf']").first["href"]
    get thumb

    assert_response :success
    assert_equal "image/png", response.media_type
    get scan_link

    assert_response :success
    assert_equal "application/pdf", response.media_type
    get studio_entity_records_path(@table, format: :csv)

    assert_includes response.body, "photo.png, scan.pdf"
    get edit_studio_entity_record_path(@table, row.key)

    assert_select "li.file-chip", count: 2
    assert_select "input[type=file][multiple]"
    patch studio_entity_record_path(@table, row.key), params: {record: {scans: ["", photo.id]}}

    assert_equal(["photo.png"], Store::Eav.new.find(@table, row.key)["scans"].pluck("name"))
    get history_studio_entity_record_path(@table, row.key)

    assert_select "dd", text: /photo\.png, scan\.pdf → photo\.png/
    sign_out
    get scan_link

    assert_redirected_to new_session_path
    get thumb

    assert_redirected_to new_session_path
  end

  test "lists in forms keep every ticked option" do
    field = MetaField.create!(meta_table: @table, label: "Tags", field_type: "multi_choice", choices: %w[Rent Sale])
    post studio_entity_records_path(@table), params: {record: {name: "Lease", tags: ["", "Rent", "Sale"]}}

    assert_equal %w[Rent Sale], Store::Eav.new.list(@table).rows.first[field.name]
  end

  test "limits and kinds come from the company settings" do
    patch studio_site_path, params: {site: {upload_kinds: "images", upload_limit: "1"}}

    assert_equal ["images", 1], [Site.upload_kinds, Site.upload_limit]
    post uploads_path, params: {field_id: @field.id, file: upload("scan.pdf", "application/pdf")}

    assert_response :unprocessable_entity
    assert_equal "This kind of file is not allowed", response.body
    get studio_site_path

    assert_select "select[name='site[upload_kinds]'] option[selected][value=images]"
    get new_studio_entity_record_path(@table)

    assert_select "input[type=file][accept*='image/png']"
    assert_select "label.dropzone", text: /Up to 1 MB each/
  end

  test "storage page counts files and tidies up unused ones" do
    photo = send_file("photo.png", "image/png")
    send_file("scan.pdf", "application/pdf")
    post studio_entity_records_path(@table), params: {record: {name: "Lease", scans: [photo.id]}}
    get studio_database_path

    assert_select "p", text: /2 files/
    travel 2.hours do
      post sweep_studio_database_path

      assert_redirected_to studio_database_path
      follow_redirect!

      assert_select "div", text: /1 unused file removed/
    end

    assert_equal [photo.id], ActiveStorage::Blob.pluck(:id)
    perform_enqueued_jobs { delete studio_entity_path(@table) }

    assert_equal 0, ActiveStorage::Blob.count
  end

  test "picture blocks show an uploaded picture" do
    page = Page.create!(title: "Home")
    post studio_page_widgets_path(page, kind: "image")
    widget = page.widgets.last
    patch(
      studio_page_widget_path(page, widget),
      params: {settings: {title: "Team"}, widget: {image: upload("photo.png", "image/png")}}
    )

    assert_predicate widget.reload.image, :attached?
    get app_page_path(page)

    assert_select "img[src*='/rails/active_storage/representations/proxy/']"
    get builder_studio_page_path(page, widget: widget.id)

    assert_select "span", text: "photo.png"
    patch(
      studio_page_widget_path(page, widget),
      params: {settings: {title: "Team"}, widget: {image: upload("scan.pdf", "application/pdf")}}
    )
    follow_redirect!

    assert_select "div", text: /This kind of file is not allowed/
    assert_predicate widget.reload.image, :attached?
    patch studio_page_widget_path(page, widget), params: {settings: {title: "Team"}, widget: {remove_image: "1"}}

    assert_not widget.reload.image.attached?
  end

  test "backups list files and copy them next to the JSON" do
    photo = send_file("photo.png", "image/png")
    post studio_entity_records_path(@table), params: {record: {name: "Lease", scans: [photo.id]}}
    path = Backup.write!(files: true)
    data = JSON.parse(File.read(path))

    assert_equal([photo.key], data["entities"].first["files"].pluck("key"))
    copy = Dir.glob(path.dirname.join("*-files", photo.key)).first

    assert copy
    assert_equal 370, File.size(copy)
  end
end
