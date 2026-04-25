class Order < ApplicationRecord
  STATUSES = %w[placed confirmed preparing out_for_delivery delivered cancelled].freeze

  belongs_to :user
  belongs_to :restaurant
  has_many :order_items, dependent: :destroy
  has_many :menu_items, through: :order_items

  validates :total_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :restaurant_id, presence: true
end
