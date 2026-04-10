class CreateProperties < ActiveRecord::Migration[8.1]
  def change
    create_table :properties do |t|
      t.string :title, null: false
      t.string :address, null: false
      t.integer :price_cents, null: false
      t.integer :bedrooms, null: false
      t.string :property_type, null: false
      t.string :status, null: false, default: "active"
      t.timestamps null: false
    end

    add_index :properties, :price_cents
    add_index :properties, :bedrooms
    add_index :properties, :property_type
    add_index :properties, :status
    add_index :properties, %i[property_type bedrooms price_cents], name: "index_properties_search"
  end
end

