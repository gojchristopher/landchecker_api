class CreateWatchlistItems < ActiveRecord::Migration[8.1]
  def change
    create_table :watchlist_items do |t|
      t.references :user, null: false, foreign_key: true, index: true
      t.references :property, null: false, foreign_key: true, index: true
      t.timestamps null: false
    end

    add_index :watchlist_items, %i[user_id property_id], unique: true
  end
end

