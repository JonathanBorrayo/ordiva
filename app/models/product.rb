class Product < ApplicationRecord
  belongs_to :category
  belongs_to :supplier, optional: true
  has_many :stock_movements, dependent: :restrict_with_error
  has_many :sale_items, dependent: :restrict_with_error

  validates :name, :sku, presence: true
  validates :sku, uniqueness: { case_sensitive: false }
  validates :cost_price, :sale_price, numericality: { greater_than_or_equal_to: 0 }
  validates :stock, :min_stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :low_stock, -> { where("stock <= min_stock") }

  def low_stock? = stock <= min_stock
end