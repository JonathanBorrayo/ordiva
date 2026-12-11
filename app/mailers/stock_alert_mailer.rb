class StockAlertMailer < ApplicationMailer
  def low_stock(product)
    @product = product
    recipients = User.administrador.pluck(:email)
    return if recipients.empty?

    mail to: recipients, subject: "Stock bajo: #{product.name} (#{product.stock} en existencia)"
  end
end