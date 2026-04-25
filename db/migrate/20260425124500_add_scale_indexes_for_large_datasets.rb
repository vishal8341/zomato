class AddScaleIndexesForLargeDatasets < ActiveRecord::Migration[8.1]
  def up
    add_index :restaurants, [:rating, :id], name: "index_restaurants_on_rating_and_id"
    add_index :restaurants, [:cuisine, :rating, :id], name: "index_restaurants_on_cuisine_rating_id"
    add_index :menu_items, [:restaurant_id, :is_available, :id], name: "index_menu_items_on_restaurant_availability_id"

    return unless postgres?

    execute "CREATE EXTENSION IF NOT EXISTS pg_trgm;"
    execute <<~SQL
      CREATE INDEX IF NOT EXISTS index_restaurants_on_name_trgm
      ON restaurants USING gin (name gin_trgm_ops);
    SQL
    execute <<~SQL
      CREATE INDEX IF NOT EXISTS index_restaurants_on_cuisine_trgm
      ON restaurants USING gin (cuisine gin_trgm_ops);
    SQL
  end

  def down
    remove_index :menu_items, name: "index_menu_items_on_restaurant_availability_id"
    remove_index :restaurants, name: "index_restaurants_on_cuisine_rating_id"
    remove_index :restaurants, name: "index_restaurants_on_rating_and_id"

    return unless postgres?

    execute "DROP INDEX IF EXISTS index_restaurants_on_cuisine_trgm;"
    execute "DROP INDEX IF EXISTS index_restaurants_on_name_trgm;"
  end

  private

  def postgres?
    connection.adapter_name.downcase.include?("postgres")
  end
end
