require "test_helper"

class StockAlertMailerTest < ActionMailer::TestCase
  test "low_stock" do
    mail = StockAlertMailer.low_stock
    assert_equal "Low stock", mail.subject
    assert_equal [ "to@example.org" ], mail.to
    assert_equal [ "from@example.com" ], mail.from
    assert_match "Hi", mail.body.encoded
  end
end
