class StockMovement < ApplicationRecord
  belongs_to :product
  belongs_to :user, optional: true
  belongs_to :sale, optional: true
  enum :kind, { entrada: 0, salida: 1, ajuste: 2 }

  validates :kind, presence: true
  validates :quantity, numericality: { only_integer: true, other_than: 0 }
  validate :enough_stock, if: -> { salida? || ajuste? }

  after_create :apply_to_stock
  after_create_commit :enqueue_low_stock_alert, if: :crossed_low_stock?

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
    before = product.stock
    product.update!(stock: before + signed_quantity)
    @crossed_low_stock = before > product.min_stock && product.stock <= product.min_stock
  end

  def crossed_low_stock? = @crossed_low_stock

  def enqueue_low_stock_alert
    LowStockAlertJob.perform_later(product_id)
  end
end