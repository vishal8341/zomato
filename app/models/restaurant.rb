class Restaurant < ApplicationRecord
  has_many :menu_items, dependent: :restrict_with_exception
  has_many :orders, dependent: :restrict_with_exception

  validates :name, presence: true
  validates :cuisine, presence: true
  validates :location, presence: true
  validates :rating,
            numericality: { greater_than_or_equal_to: 0.0, less_than_or_equal_to: 5.0 },
            allow_nil: true
end
