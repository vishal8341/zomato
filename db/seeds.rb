# Idempotent seeds for Zomato-like MVP.

puts "Cleaning old seed data..."
OrderItem.delete_all
Order.delete_all
MenuItem.delete_all
Restaurant.delete_all
User.delete_all

puts "Seeding users..."
users_data = [
  { name: "Vishal Sharma", email: "vishal@example.com" },
  { name: "Priya Nair", email: "priya@example.com" },
  { name: "Arjun Mehta", email: "arjun@example.com" },
  { name: "Neha Kapoor", email: "neha@example.com" },
  { name: "Rahul Verma", email: "rahul@example.com" }
]

users_data.each do |attrs|
  User.find_or_create_by!(email: attrs[:email]) do |user|
    user.name = attrs[:name]
  end
end

puts "Seeding restaurants..."
restaurants_data = [
  { name: "Spice Route", cuisine: "North Indian", rating: 4.4, location: "Indiranagar, Bengaluru" },
  { name: "Bella Pasta", cuisine: "Italian", rating: 4.2, location: "Koramangala, Bengaluru" },
  { name: "Wok Express", cuisine: "Chinese", rating: 4.0, location: "HSR Layout, Bengaluru" },
  { name: "Taco Villa", cuisine: "Mexican", rating: 4.1, location: "Whitefield, Bengaluru" },
  { name: "Sushi Bay", cuisine: "Japanese", rating: 4.5, location: "MG Road, Bengaluru" },
  { name: "Grill House", cuisine: "American", rating: 3.9, location: "BTM Layout, Bengaluru" },
  { name: "Curry Leaf", cuisine: "South Indian", rating: 4.3, location: "Jayanagar, Bengaluru" },
  { name: "Falafel Corner", cuisine: "Middle Eastern", rating: 4.0, location: "Marathahalli, Bengaluru" },
  { name: "Noodle Nest", cuisine: "Thai", rating: 4.1, location: "Electronic City, Bengaluru" },
  { name: "Bombay Bistro", cuisine: "Maharashtrian", rating: 4.2, location: "Rajajinagar, Bengaluru" }
]

restaurants = restaurants_data.map do |attrs|
  restaurant = Restaurant.find_or_initialize_by(name: attrs[:name], location: attrs[:location])
  restaurant.assign_attributes(cuisine: attrs[:cuisine], rating: attrs[:rating])
  restaurant.save!
  restaurant
end

puts "Seeding menu items (50 total)..."
menu_templates = [
  "Chef Special",
  "Classic Bowl",
  "Signature Platter",
  "Street Style Combo",
  "House Dessert"
]

restaurants.each_with_index do |restaurant, idx|
  menu_templates.each_with_index do |template, template_idx|
    item_name = "#{template} #{idx + 1}"
    base_price = 140 + (idx * 15) + (template_idx * 25)
    is_available = template_idx != 4

    item = MenuItem.find_or_initialize_by(restaurant: restaurant, name: item_name)
    item.assign_attributes(
      price: base_price,
      is_available: is_available
    )
    item.save!
  end
end

puts "Seed completed successfully."
puts "Users: #{User.count}, Restaurants: #{Restaurant.count}, MenuItems: #{MenuItem.count}"
