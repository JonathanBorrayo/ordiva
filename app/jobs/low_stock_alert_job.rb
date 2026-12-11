class LowStockAlertJob < ApplicationJob
  queue_as :default

  def perform(product_id)
    product = Product.find_by(id: product_id)
    return unless product&.low_stock?

    StockAlertMailer.low_stock(product).deliver_now
  end
end