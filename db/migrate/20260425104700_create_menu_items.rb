class CreateMenuItems < ActiveRecord::Migration[8.1]
  def change
    create_table :menu_items do |t|
      t.string :name, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.references :restaurant, null: false, foreign_key: true
      t.boolean :is_available, null: false, default: true

      t.timestamps
    end

    add_index :menu_items, [:restaurant_id, :is_available]
    add_index :menu_items, [:restaurant_id, :name], unique: true
  end
end
