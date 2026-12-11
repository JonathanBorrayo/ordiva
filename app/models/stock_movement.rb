class StockMovement < ApplicationRecord
  belongs_to :product
  belongs_to :user, optional: true
  enum :kind, { entrada: 0, salida: 1, ajuste: 2 }

  validates :kind, presence: true
  validates :quantity, numericality: { only_integer: true, other_than: 0 }
  validate :enough_stock, if: :salida?

  after_create :apply_to_stock

  def signed_quantity
    salida? ? -quantity.abs : (ajuste? ? quantity : quantity.abs)
  end
  
  private

  def enough_stock
    errors.add(:quantity, "supera las existencias") if product && quantity.to_i.abs > product.stock
  end

  def apply_to_stock
    product.lock!
    product.update!(stock: product.stock + signed_quantity)
  end
end