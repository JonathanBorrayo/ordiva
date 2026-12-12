require "test_helper"

class SaleItemTest < ActiveSupport::TestCase
  test "la cantidad debe ser mayor a cero" do
    item = SaleItem.new(product: products(:cafe), quantity: 0)
    assert_not item.valid?
    assert item.errors[:quantity].any?
  end
end