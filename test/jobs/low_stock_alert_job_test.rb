require "test_helper"

class LowStockAlertJobTest < ActiveJob::TestCase
  include ActionMailer::TestHelper

  test "envía el correo si el producto sigue bajo" do
    assert_emails 1 do
      LowStockAlertJob.perform_now(products(:filtro).id)
    end
  end

  test "no envía nada si ya se reabasteció" do
    assert_no_emails do
      LowStockAlertJob.perform_now(products(:cafe).id)
    end
  end
end