require "rails_helper"

RSpec.describe OrderCreationService do
  describe ".call" do
    let(:user) { User.create!(name: "User One", email: "user1@example.com") }
    let(:restaurant) do
      Restaurant.create!(name: "Spice Route", cuisine: "North Indian", rating: 4.5, location: "Indiranagar")
    end
    let(:menu_item) do
      MenuItem.create!(restaurant: restaurant, name: "Paneer Bowl", price: 250, is_available: true)
    end

    it "creates order and order items for valid input" do
      result = described_class.call(
        user_id: user.id,
        items: [{ menu_item_id: menu_item.id, quantity: 2 }],
        status: "placed"
      )

      expect(result[:success]).to be(true)
      expect(result[:data]).to be_persisted
      expect(result[:data].restaurant_id).to eq(restaurant.id)
      expect(result[:data].order_items.count).to eq(1)
      expect(result[:data].total_price).to eq(500)
    end

    it "returns errors for invalid input" do
      result = described_class.call(user_id: user.id, items: [], status: "placed")

      expect(result[:success]).to be(false)
      expect(result[:errors]).to include("Items must be provided")
    end

    it "returns errors when menu item is unavailable" do
      menu_item.update!(is_available: false)

      result = described_class.call(
        user_id: user.id,
        items: [{ menu_item_id: menu_item.id, quantity: 1 }],
        status: "placed"
      )

      expect(result[:success]).to be(false)
      expect(result[:errors].join(" ")).to include("unavailable")
    end

    it "returns errors when items belong to different restaurants" do
      second_restaurant = Restaurant.create!(
        name: "Wok Express",
        cuisine: "Chinese",
        rating: 4.2,
        location: "HSR Layout"
      )
      second_menu_item = MenuItem.create!(
        restaurant: second_restaurant,
        name: "Noodles",
        price: 200,
        is_available: true
      )

      result = described_class.call(
        user_id: user.id,
        items: [
          { menu_item_id: menu_item.id, quantity: 1 },
          { menu_item_id: second_menu_item.id, quantity: 1 }
        ],
        status: "placed"
      )

      expect(result[:success]).to be(false)
      expect(result[:errors]).to include("All menu items must belong to a single restaurant")
    end

    it "aggregates duplicate menu item rows into one line item" do
      result = described_class.call(
        user_id: user.id,
        items: [
          { menu_item_id: menu_item.id, quantity: 1 },
          { menu_item_id: menu_item.id, quantity: 2 }
        ],
        status: "placed"
      )

      expect(result[:success]).to be(true)
      expect(result[:data].order_items.count).to eq(1)
      expect(result[:data].order_items.first.quantity).to eq(3)
      expect(result[:data].total_price).to eq(750)
    end

    it "returns not found for deleted menu items" do
      deleted_id = menu_item.id
      menu_item.destroy!

      result = described_class.call(
        user_id: user.id,
        items: [{ menu_item_id: deleted_id, quantity: 1 }],
        status: "placed"
      )

      expect(result[:success]).to be(false)
      expect(result[:errors].join(" ")).to include("menu_item not found")
    end

    it "returns graceful error when a foreign key race happens" do
      allow_any_instance_of(OrderItem).to receive(:save!).and_raise(ActiveRecord::InvalidForeignKey)

      result = described_class.call(
        user_id: user.id,
        items: [{ menu_item_id: menu_item.id, quantity: 1 }],
        status: "placed"
      )

      expect(result[:success]).to be(false)
      expect(result[:errors]).to include("One or more menu items are no longer available")
    end
  end
end
