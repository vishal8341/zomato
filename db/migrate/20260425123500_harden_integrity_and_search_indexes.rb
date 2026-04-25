class HardenIntegrityAndSearchIndexes < ActiveRecord::Migration[8.1]
  def up
    add_reference :orders, :restaurant, foreign_key: true

    execute <<~SQL.squish
      UPDATE orders
      SET restaurant_id = (
        SELECT menu_items.restaurant_id
        FROM order_items
        INNER JOIN menu_items ON menu_items.id = order_items.menu_item_id
        WHERE order_items.order_id = orders.id
        LIMIT 1
      )
      WHERE restaurant_id IS NULL
    SQL

    add_index :restaurants, "LOWER(name)", name: "index_restaurants_on_lower_name"
    add_index :restaurants, "LOWER(cuisine)", name: "index_restaurants_on_lower_cuisine"
    add_index :users, "LOWER(email)", unique: true, name: "index_users_on_lower_email"

    add_check_constraint :menu_items, "price > 0", name: "menu_items_price_positive"
    add_check_constraint :orders, "total_price >= 0", name: "orders_total_price_non_negative"
    add_check_constraint :order_items, "quantity > 0", name: "order_items_quantity_positive"
    add_check_constraint :order_items, "price >= 0", name: "order_items_price_non_negative"
    add_check_constraint :restaurants, "rating IS NULL OR (rating >= 0 AND rating <= 5)", name: "restaurants_rating_range"
  end

  def down
    remove_check_constraint :restaurants, name: "restaurants_rating_range"
    remove_check_constraint :order_items, name: "order_items_price_non_negative"
    remove_check_constraint :order_items, name: "order_items_quantity_positive"
    remove_check_constraint :orders, name: "orders_total_price_non_negative"
    remove_check_constraint :menu_items, name: "menu_items_price_positive"

    remove_index :users, name: "index_users_on_lower_email"
    remove_index :restaurants, name: "index_restaurants_on_lower_cuisine"
    remove_index :restaurants, name: "index_restaurants_on_lower_name"

    remove_reference :orders, :restaurant, foreign_key: true
  end
end
