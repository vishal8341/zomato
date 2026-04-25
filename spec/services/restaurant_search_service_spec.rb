require "rails_helper"

RSpec.describe RestaurantSearchService do
  describe ".call" do
    it "returns matching restaurants by partial name and cuisine, ordered by rating desc" do
      r1 = Restaurant.create!(name: "Spice Route", cuisine: "North Indian", rating: 4.7, location: "A")
      r2 = Restaurant.create!(name: "Indian Bistro", cuisine: "Indian", rating: 4.3, location: "B")
      Restaurant.create!(name: "Bella Pasta", cuisine: "Italian", rating: 4.9, location: "C")

      result = described_class.call(query: "indi")

      expect(result[:success]).to be(true)
      expect(result[:data]).to eq([r1, r2])
    end

    it "returns error for blank query" do
      Restaurant.create!(name: "Spice Route", cuisine: "North Indian", rating: 4.7, location: "A")

      result = described_class.call(query: " ")

      expect(result[:success]).to be(false)
      expect(result[:errors]).to include("Query must be present")
      expect(result[:data]).to be_empty
    end

    it "limits results to 20 rows" do
      25.times do |idx|
        Restaurant.create!(
          name: "Spice #{idx}",
          cuisine: "North Indian",
          rating: 3.0 + (idx % 3),
          location: "Loc #{idx}"
        )
      end

      result = described_class.call(query: "spice")

      expect(result[:success]).to be(true)
      expect(result[:data].size).to eq(20)
    end

    it "supports cursor pagination for large datasets" do
      top = Restaurant.create!(name: "Top Spice", cuisine: "Indian", rating: 5.0, location: "A")
      second = Restaurant.create!(name: "Second Spice", cuisine: "Indian", rating: 4.9, location: "B")
      third = Restaurant.create!(name: "Third Spice", cuisine: "Indian", rating: 4.8, location: "C")

      page_1 = described_class.call(query: "spice")
      cursor = { last_rating: page_1[:data].last.rating, last_id: page_1[:data].last.id }
      page_2 = described_class.call(query: "spice", cursor: cursor)

      expect(page_1[:success]).to be(true)
      expect(page_1[:data]).to include(top, second, third)
      expect(page_2[:success]).to be(true)
      expect(page_2[:data]).to be_empty
    end
  end
end
