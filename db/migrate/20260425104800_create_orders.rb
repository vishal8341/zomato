class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.decimal :total_price, precision: 10, scale: 2, null: false, default: 0
      t.string :status, null: false, default: "placed"

      t.timestamps
    end

    add_index :orders, :status
    add_index :orders, :created_at
    add_index :orders, [:user_id, :created_at]
  end
end
