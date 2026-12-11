class StockMovement < ApplicationRecord
  belongs_to :product
  belongs_to :user, optional: true
  enum :kind, { entrada: 0, salida: 1, ajuste: 2 }

  validates :kind, presence: true
  validates :quantity, numericality: { only_integer: true, other_than: 0 }
  validate :enough_stock, if: -> { salida? || ajuste? }

  after_create :apply_to_stock

  def signed_quantity
    salida? ? -quantity.abs : (ajuste? ? quantity : quantity.abs)
  end
  
  private

  def enough_stock
    return unless product && quantity
    errors.add(:quantity, "supera las existencias") if product.stock + signed_quantity < 0
  end

  def apply_to_stock
    product.lock!
    product.update!(stock: product.stock + signed_quantity)
  end
end