class StockAlertMailerPreview < ActionMailer::Preview
  def low_stock
    StockAlertMailer.low_stock(Product.order(:stock).first)
  end
end