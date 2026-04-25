require "rails_helper"

RSpec.describe User, type: :model do
  describe "email normalization and validation" do
    it "normalizes email before validation" do
      user = described_class.create!(name: "Test User", email: "  TEST@Example.COM ")

      expect(user.email).to eq("test@example.com")
    end

    it "enforces case-insensitive uniqueness" do
      described_class.create!(name: "User One", email: "first@example.com")
      duplicate = described_class.new(name: "User Two", email: "FIRST@example.com")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:email]).to include("has already been taken")
    end

    it "rejects invalid email format" do
      user = described_class.new(name: "Bad Email", email: "not-an-email")

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("is invalid")
    end
  end
end
