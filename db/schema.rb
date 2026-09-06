ActiveRecord::Schema[8.1].define(version: 2024_10_20_095312) do
  create_table("active_storage_attachments", force: :cascade) do |t|
    t.integer("blob_id", null: false)
    t.datetime("created_at", null: false)
    t.string("name", null: false)
    t.integer("record_id", null: false)
    t.string("record_type", null: false)
    t.index(["blob_id"], name: "index_active_storage_attachments_on_blob_id")
    t.index(
      ["record_type", "record_id", "name", "blob_id"],
      name: "index_active_storage_attachments_uniqueness",
      unique: true
    )
  end

  create_table("active_storage_blobs", force: :cascade) do |t|
    t.bigint("byte_size", null: false)
    t.string("checksum")
    t.string("content_type")
    t.datetime("created_at", null: false)
    t.string("filename", null: false)
    t.string("key", null: false)
    t.text("metadata")
    t.string("service_name", null: false)
    t.index(["key"], name: "index_active_storage_blobs_on_key", unique: true)
  end

  create_table("active_storage_variant_records", force: :cascade) do |t|
    t.integer("blob_id", null: false)
    t.string("variation_digest", null: false)
    t.index(["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true)
  end

  create_table("activities", force: :cascade) do |t|
    t.string("action", null: false)
    t.datetime("created_at", null: false)
    t.text("diff")
    t.string("label")
    t.integer("meta_table_id")
    t.bigint("record_key")
    t.string("subject", null: false)
    t.integer("user_id")
    t.index(["created_at"], name: "index_activities_on_created_at")
    t.index(["meta_table_id", "created_at"], name: "index_activities_on_meta_table_id_and_created_at")
    t.index(["meta_table_id", "record_key"], name: "index_activities_on_meta_table_id_and_record_key")
    t.index(["user_id"], name: "index_activities_on_user_id")
  end

  create_table("meta_fields", force: :cascade) do |t|
    t.datetime("created_at", null: false)
    t.string("field_type", null: false)
    t.string("label", null: false)
    t.integer("meta_table_id", null: false)
    t.string("name", null: false)
    t.text("options")
    t.integer("position", default: 0, null: false)
    t.boolean("required", default: false, null: false)
    t.datetime("updated_at", null: false)
    t.index(["meta_table_id", "name"], name: "index_meta_fields_on_meta_table_id_and_name", unique: true)
  end

  create_table("meta_records", force: :cascade) do |t|
    t.datetime("created_at", null: false)
    t.bigint("key", null: false)
    t.integer("meta_table_id", null: false)
    t.datetime("updated_at", null: false)
    t.index(["meta_table_id", "created_at"], name: "index_meta_records_on_meta_table_id_and_created_at")
    t.index(["meta_table_id", "key"], name: "index_meta_records_on_meta_table_id_and_key", unique: true)
  end

  create_table("meta_relations", force: :cascade) do |t|
    t.datetime("created_at", null: false)
    t.string("kind", default: "many_to_one", null: false)
    t.integer("meta_field_id", null: false)
    t.integer("source_table_id", null: false)
    t.integer("target_table_id", null: false)
    t.datetime("updated_at", null: false)
    t.index(["meta_field_id"], name: "index_meta_relations_on_meta_field_id", unique: true)
    t.index(["source_table_id"], name: "index_meta_relations_on_source_table_id")
    t.index(["target_table_id"], name: "index_meta_relations_on_target_table_id")
  end

  create_table("meta_tables", force: :cascade) do |t|
    t.datetime("created_at", null: false)
    t.string("label", null: false)
    t.string("name", null: false)
    t.bigint("next_key", default: 1, null: false)
    t.datetime("updated_at", null: false)
    t.index(["name"], name: "index_meta_tables_on_name", unique: true)
  end

  create_table("meta_values", force: :cascade) do |t|
    t.integer("meta_field_id", null: false)
    t.integer("meta_record_id", null: false)
    t.text("value")
    t.index(["meta_field_id"], name: "index_meta_values_on_meta_field_id")
    t.index(
      ["meta_record_id", "meta_field_id"],
      name: "index_meta_values_on_meta_record_id_and_meta_field_id",
      unique: true
    )
  end

  create_table("pages", force: :cascade) do |t|
    t.datetime("created_at", null: false)
    t.boolean("in_menu", default: true, null: false)
    t.string("period")
    t.integer("position", default: 0, null: false)
    t.string("slug", null: false)
    t.string("title", null: false)
    t.datetime("updated_at", null: false)
    t.string("visibility", default: "users", null: false)
    t.index(["slug"], name: "index_pages_on_slug", unique: true)
  end

  create_table("sessions", force: :cascade) do |t|
    t.datetime("created_at", null: false)
    t.string("ip_address")
    t.datetime("updated_at", null: false)
    t.string("user_agent")
    t.integer("user_id", null: false)
    t.index(["user_id"], name: "index_sessions_on_user_id")
  end

  create_table("settings", force: :cascade) do |t|
    t.datetime("created_at", null: false)
    t.string("name", null: false)
    t.datetime("updated_at", null: false)
    t.text("value")
    t.index(["name"], name: "index_settings_on_name", unique: true)
  end

  create_table("users", force: :cascade) do |t|
    t.datetime("created_at", null: false)
    t.integer("created_by_id")
    t.string("email_address", null: false)
    t.string("locale")
    t.string("name", null: false)
    t.string("password_digest", null: false)
    t.integer("role", default: 0, null: false)
    t.datetime("updated_at", null: false)
    t.index(["created_by_id"], name: "index_users_on_created_by_id")
    t.index(["email_address"], name: "index_users_on_email_address", unique: true)
  end

  create_table("widgets", force: :cascade) do |t|
    t.datetime("created_at", null: false)
    t.integer("h", default: 4, null: false)
    t.string("kind", null: false)
    t.integer("meta_table_id")
    t.integer("page_id", null: false)
    t.text("settings")
    t.datetime("updated_at", null: false)
    t.integer("w", default: 4, null: false)
    t.integer("x", default: 0, null: false)
    t.integer("y", default: 0, null: false)
    t.index(["meta_table_id"], name: "index_widgets_on_meta_table_id")
    t.index(["page_id"], name: "index_widgets_on_page_id")
  end

  add_foreign_key("active_storage_attachments", "active_storage_blobs", column: "blob_id")
  add_foreign_key("active_storage_variant_records", "active_storage_blobs", column: "blob_id")
  add_foreign_key("activities", "meta_tables", on_delete: :nullify)
  add_foreign_key("activities", "users", on_delete: :nullify)
  add_foreign_key("meta_fields", "meta_tables")
  add_foreign_key("meta_records", "meta_tables")
  add_foreign_key("meta_relations", "meta_fields")
  add_foreign_key("meta_relations", "meta_tables", column: "source_table_id")
  add_foreign_key("meta_relations", "meta_tables", column: "target_table_id")
  add_foreign_key("meta_values", "meta_fields")
  add_foreign_key("meta_values", "meta_records")
  add_foreign_key("sessions", "users")
  add_foreign_key("users", "users", column: "created_by_id", on_delete: :nullify)
  add_foreign_key("widgets", "meta_tables")
  add_foreign_key("widgets", "pages")
end
