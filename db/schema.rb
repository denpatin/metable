ActiveRecord::Schema[8.1].define(version: 2024_10_20_095312) do
  enable_extension("pg_catalog.plpgsql")

  create_table("companies", force: :cascade) do |t|
    t.string("name", null: false)
    t.string("slug", null: false)
    t.datetime("ready_at")
    t.datetime("created_at", null: false)
    t.datetime("updated_at", null: false)
    t.index(["slug"], name: "index_companies_on_slug", unique: true)
  end
end
