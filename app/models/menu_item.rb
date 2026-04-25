class MenuItem < ApplicationRecord
  belongs_to :restaurant
  has_many :order_items, dependent: :restrict_with_exception
  has_many :orders, through: :order_items

  validates :name, presence: true, uniqueness: { scope: :restaurant_id }
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :is_available, inclusion: { in: [true, false] }
end
