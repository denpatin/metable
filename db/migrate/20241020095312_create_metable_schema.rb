class CreateMetableSchema < ActiveRecord::Migration[8.1]
  def change
    create_table(:users) do |t|
      t.string(:email_address, null: false)
      t.string(:password_digest, null: false)
      t.string(:name, null: false)
      t.integer(:role, null: false, default: 0)
      t.string(:locale)
      t.references(:created_by, foreign_key: {to_table: :users, on_delete: :nullify})
      t.timestamps
    end

    add_index(:users, :email_address, unique: true)

    create_table(:sessions) do |t|
      t.references(:user, null: false, foreign_key: true)
      t.string(:ip_address)
      t.string(:user_agent)
      t.timestamps
    end

    create_table(:meta_tables) do |t|
      t.string(:name, null: false)
      t.string(:label, null: false)
      t.bigint(:next_key, null: false, default: 1)
      t.timestamps
    end

    add_index(:meta_tables, :name, unique: true)

    create_table(:meta_fields) do |t|
      t.references(:meta_table, null: false, foreign_key: true, index: false)
      t.string(:name, null: false)
      t.string(:label, null: false)
      t.string(:field_type, null: false)
      t.boolean(:required, null: false, default: false)
      t.integer(:position, null: false, default: 0)
      t.text(:options)
      t.timestamps
    end

    add_index(:meta_fields, [:meta_table_id, :name], unique: true)

    create_table(:meta_relations) do |t|
      t.references(:meta_field, null: false, foreign_key: true, index: {unique: true})
      t.references(:source_table, null: false, foreign_key: {to_table: :meta_tables})
      t.references(:target_table, null: false, foreign_key: {to_table: :meta_tables})
      t.string(:kind, null: false, default: "many_to_one")
      t.timestamps
    end

    create_table(:meta_records) do |t|
      t.references(:meta_table, null: false, foreign_key: true, index: false)
      t.bigint(:key, null: false)
      t.timestamps
    end

    add_index(:meta_records, [:meta_table_id, :key], unique: true)
    add_index(:meta_records, [:meta_table_id, :created_at])

    create_table(:meta_values) do |t|
      t.references(:meta_record, null: false, foreign_key: true, index: false)
      t.references(:meta_field, null: false, foreign_key: true)
      t.text(:value)
    end

    add_index(:meta_values, [:meta_record_id, :meta_field_id], unique: true)

    create_table(:settings) do |t|
      t.string(:name, null: false)
      t.text(:value)
      t.timestamps
    end

    add_index(:settings, :name, unique: true)

    create_table(:pages) do |t|
      t.string(:title, null: false)
      t.string(:slug, null: false)
      t.integer(:position, null: false, default: 0)
      t.string(:visibility, null: false, default: "users")
      t.boolean(:in_menu, null: false, default: true)
      t.string(:period)
      t.timestamps
    end

    add_index(:pages, :slug, unique: true)

    create_table(:widgets) do |t|
      t.references(:page, null: false, foreign_key: true)
      t.references(:meta_table, foreign_key: true)
      t.string(:kind, null: false)
      t.integer(:x, null: false, default: 0)
      t.integer(:y, null: false, default: 0)
      t.integer(:w, null: false, default: 4)
      t.integer(:h, null: false, default: 4)
      t.text(:settings)
      t.timestamps
    end

    create_table(:activities) do |t|
      t.references(:user, foreign_key: {on_delete: :nullify})
      t.references(:meta_table, foreign_key: {on_delete: :nullify}, index: false)
      t.string(:action, null: false)
      t.string(:subject, null: false)
      t.string(:label)
      t.bigint(:record_key)
      t.text(:diff)
      t.datetime(:created_at, null: false)
    end

    add_index(:activities, :created_at)
    add_index(:activities, [:meta_table_id, :record_key])
    add_index(:activities, [:meta_table_id, :created_at])

    create_table(:active_storage_blobs) do |t|
      t.string(:key, null: false)
      t.string(:filename, null: false)
      t.string(:content_type)
      t.text(:metadata)
      t.string(:service_name, null: false)
      t.bigint(:byte_size, null: false)
      t.string(:checksum)
      t.datetime(:created_at, null: false)
    end

    add_index(:active_storage_blobs, :key, unique: true)

    create_table(:active_storage_attachments) do |t|
      t.string(:name, null: false)
      t.references(:record, null: false, polymorphic: true, index: false)
      t.references(:blob, null: false, foreign_key: {to_table: :active_storage_blobs})
      t.datetime(:created_at, null: false)
    end

    add_index(
      :active_storage_attachments,
      [:record_type, :record_id, :name, :blob_id],
      name: :index_active_storage_attachments_uniqueness,
      unique: true
    )

    create_table(:active_storage_variant_records) do |t|
      t.references(:blob, null: false, index: false, foreign_key: {to_table: :active_storage_blobs})
      t.string(:variation_digest, null: false)
    end

    add_index(
      :active_storage_variant_records,
      [:blob_id, :variation_digest],
      name: :index_active_storage_variant_records_uniqueness,
      unique: true
    )
  end
end
