# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_04_25_124500) do
  create_table "menu_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "is_available", default: true, null: false
    t.string "name", null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.integer "restaurant_id", null: false
    t.datetime "updated_at", null: false
    t.index ["restaurant_id", "is_available", "id"], name: "index_menu_items_on_restaurant_availability_id"
    t.index ["restaurant_id", "is_available"], name: "index_menu_items_on_restaurant_id_and_is_available"
    t.index ["restaurant_id", "name"], name: "index_menu_items_on_restaurant_id_and_name", unique: true
    t.index ["restaurant_id"], name: "index_menu_items_on_restaurant_id"
    t.check_constraint "price > 0", name: "menu_items_price_positive"
  end

  create_table "order_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "menu_item_id", null: false
    t.integer "order_id", null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.integer "quantity", null: false
    t.datetime "updated_at", null: false
    t.index ["menu_item_id"], name: "index_order_items_on_menu_item_id"
    t.index ["order_id", "menu_item_id"], name: "index_order_items_on_order_id_and_menu_item_id", unique: true
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.check_constraint "price >= 0", name: "order_items_price_non_negative"
    t.check_constraint "quantity > 0", name: "order_items_quantity_positive"
  end

  create_table "orders", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "restaurant_id"
    t.string "status", default: "placed", null: false
    t.decimal "total_price", precision: 10, scale: 2, default: "0.0", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["created_at"], name: "index_orders_on_created_at"
    t.index ["restaurant_id"], name: "index_orders_on_restaurant_id"
    t.index ["status"], name: "index_orders_on_status"
    t.index ["user_id", "created_at"], name: "index_orders_on_user_id_and_created_at"
    t.index ["user_id"], name: "index_orders_on_user_id"
    t.check_constraint "total_price >= 0", name: "orders_total_price_non_negative"
  end

  create_table "restaurants", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "cuisine", null: false
    t.string "location", null: false
    t.string "name", null: false
    t.decimal "rating", precision: 2, scale: 1
    t.datetime "updated_at", null: false
    t.index "LOWER(cuisine)", name: "index_restaurants_on_lower_cuisine"
    t.index "LOWER(name)", name: "index_restaurants_on_lower_name"
    t.index ["cuisine", "rating", "id"], name: "index_restaurants_on_cuisine_rating_id"
    t.index ["cuisine", "rating"], name: "index_restaurants_on_cuisine_and_rating"
    t.index ["cuisine"], name: "index_restaurants_on_cuisine"
    t.index ["location"], name: "index_restaurants_on_location"
    t.index ["name"], name: "index_restaurants_on_name"
    t.index ["rating", "id"], name: "index_restaurants_on_rating_and_id"
    t.index ["rating"], name: "index_restaurants_on_rating"
    t.check_constraint "rating IS NULL OR (rating >= 0 AND rating <= 5)", name: "restaurants_rating_range"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index "LOWER(email)", name: "index_users_on_lower_email", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "menu_items", "restaurants"
  add_foreign_key "order_items", "menu_items"
  add_foreign_key "order_items", "orders"
  add_foreign_key "orders", "restaurants"
  add_foreign_key "orders", "users"
end
