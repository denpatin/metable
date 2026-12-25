class CreateMetableSchema < ActiveRecord::Migration[8.1]
  def change
    create_table(:companies) do |t|
      t.string(:name, null: false)
      t.string(:slug, null: false, index: {unique: true})
      t.datetime(:ready_at)
      t.timestamps
    end
  end
end
