require "test_helper"

class StockAlertMailerTest < ActionMailer::TestCase
  test "manda la alerta solo a los administradores" do
    mail = StockAlertMailer.low_stock(products(:filtro))

    assert_equal [ users(:admin).email ], mail.to
    assert_equal "Stock bajo: Filtro de papel x100 (0 en existencia)", mail.subject
    assert_match "FIL-100", mail.body.encoded
  end
end