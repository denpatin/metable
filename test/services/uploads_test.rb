require "test_helper"

class UploadsTest < ActiveSupport::TestCase
  setup do
    @table = MetaTable.create!(label: "Contract")
    @field = MetaField.create!(meta_table: @table, label: "Scans", field_type: "files")
  end

  def upload(name, type, as: name) = Rack::Test::UploadedFile.new(file_fixture(name), type, original_filename: as)

  test "stores allowed files as entries attached to the thing" do
    entry = Uploads.store(upload("photo.png", "image/png"), field: @field)

    assert_equal %w[id name type size], entry.keys
    assert_equal ["photo.png", "image/png", 370], entry.values_at("name", "type", "size")
    assert_equal [entry["id"]], @table.files_blobs.pluck(:id)
    assert_equal [1, 370], Uploads.stats
  end

  test "sniffs the real type and applies company limits" do
    Site.update(upload_kinds: "images")
    assert_raises(Uploads::Rejected) { Uploads.store(upload("scan.pdf", "application/pdf"), field: @field) }
    assert_raises(Uploads::Rejected) { Uploads.store(upload("notes.txt", "image/png", as: "fake.png"), field: @field) }
    Site.update(upload_kinds: "documents", upload_limit: "1")
    big = Rack::Test::UploadedFile.new(
      StringIO.new("%PDF-1.4\n#{"x" * 2.megabytes}"),
      "application/pdf",
      original_filename: "big.pdf"
    )
    error = assert_raises(Uploads::Rejected) { Uploads.store(big, field: @field) }
    assert_equal "The file is larger than 1 MB", error.message
    assert_equal 0, ActiveStorage::Blob.count
    Site.update(upload_kinds: "any")

    assert_equal "text/plain", Uploads.store(upload("notes.txt", "text/plain"), field: @field)["type"]
  end

  test "a record accepts only files uploaded to its own thing" do
    other = MetaTable.create!(label: "Payroll")
    secret = Uploads.store(
      upload("scan.pdf", "application/pdf"),
      field: MetaField.create!(meta_table: other, label: "Slip", field_type: "files")
    )
    own = Uploads.store(upload("photo.png", "image/png"), field: @field)
    row = Store::Eav.new.create(@table.reload, "scans" => [secret["id"].to_s, own["id"].to_s]).row

    assert_equal [own], row["scans"]
    assert_nil Store::Eav.new.create(@table, "scans" => [secret["id"].to_s]).row["scans"]
  end

  test "sweep removes files no record uses once the grace period has passed" do
    kept = Uploads.store(upload("photo.png", "image/png"), field: @field)
    Uploads.store(upload("scan.pdf", "application/pdf"), field: @field)
    Store::Eav.new.create(@table, "scans" => [kept["id"].to_s])

    assert_equal 0, Uploads.sweep
    travel 2.hours do
      assert_equal 1, Uploads.sweep
    end

    assert_equal [kept["id"]], ActiveStorage::Blob.pluck(:id)
  end
end
