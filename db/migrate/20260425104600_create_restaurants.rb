class CreateRestaurants < ActiveRecord::Migration[8.1]
  def change
    create_table :restaurants do |t|
      t.string :name, null: false
      t.string :cuisine, null: false
      t.decimal :rating, precision: 2, scale: 1
      t.string :location, null: false

      t.timestamps
    end

    add_index :restaurants, :name
    add_index :restaurants, :cuisine
    add_index :restaurants, :rating
    add_index :restaurants, :location
    add_index :restaurants, [:cuisine, :rating]
  end
end
