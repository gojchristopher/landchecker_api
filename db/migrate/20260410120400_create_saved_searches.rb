class CreateSavedSearches < ActiveRecord::Migration[8.1]
  def change
    create_table :saved_searches do |t|
      t.references :user, null: false, foreign_key: true, index: true
      t.string :name, null: false
      t.jsonb :filters, null: false, default: {}
      t.timestamps null: false
    end

    add_index :saved_searches, [:user_id, :created_at]
  end
end
