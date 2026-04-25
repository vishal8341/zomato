require "rails_helper"

RSpec.describe "Orders API", type: :request do
  let(:user) { User.create!(name: "API User", email: "api-user@example.com") }
  let(:restaurant) do
    Restaurant.create!(name: "Bella Pasta", cuisine: "Italian", rating: 4.2, location: "Koramangala")
  end
  let(:menu_item) do
    MenuItem.create!(restaurant: restaurant, name: "Margherita Pizza", price: 300, is_available: true)
  end

  describe "POST /api/v1/orders" do
    it "creates an order for valid input" do
      post "/api/v1/orders",
           params: {
             user_id: user.id,
             status: "placed",
             items: [{ menu_item_id: menu_item.id, quantity: 2 }]
           },
           as: :json

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["user_id"]).to eq(user.id)
      expect(body["restaurant_id"]).to eq(restaurant.id)
      expect(body["items"].length).to eq(1)
      expect(body["total_price"]).to eq("600.0")
    end

    it "returns validation errors for invalid input" do
      post "/api/v1/orders",
           params: {
             user_id: user.id,
             status: "placed",
             items: []
           },
           as: :json

      expect(response).to have_http_status(:unprocessable_content)
      body = JSON.parse(response.body)
      expect(body["errors"]).to include("Items must be provided")
    end

    it "returns errors for edge case of unknown user" do
      post "/api/v1/orders",
           params: {
             user_id: 999_999,
             status: "placed",
             items: [{ menu_item_id: menu_item.id, quantity: 1 }]
           },
           as: :json

      expect(response).to have_http_status(:unprocessable_content)
      body = JSON.parse(response.body)
      expect(body["errors"]).to include("User not found")
    end
  end
end
