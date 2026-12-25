class CreateCompanySchema < ActiveRecord::Migration[8.1]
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
      t.string(:token, null: false, index: {unique: true})
      t.string(:ip_address)
      t.string(:user_agent)
      t.timestamps
    end

    create_table(:settings) do |t|
      t.string(:name, null: false)
      t.text(:value)
      t.timestamps
    end

    add_index(:settings, :name, unique: true)

    create_table(:projects) do |t|
      t.string(:name, null: false)
      t.string(:slug, null: false, index: {unique: true})
      t.datetime(:ready_at)
      t.timestamps
    end

    create_table(:memberships) do |t|
      t.references(:user, null: false, foreign_key: {on_delete: :cascade}, index: false)
      t.references(:project, null: false, foreign_key: {on_delete: :cascade})
      t.timestamps
    end

    add_index(:memberships, %i[user_id project_id], unique: true)
  end
end
