require "test_helper"

class ProductTest < ActiveSupport::TestCase
  test "el SKU es obligatorio y único" do
    product = Product.new(name: "Otro café", sku: "caf-500", category: categories(:abarrotes))
    assert_not product.valid?
    assert product.errors[:sku].any?
  end

  test "low_stock incluye productos en o debajo del mínimo" do
    products(:taza).update!(stock: 10)
    low = Product.low_stock
    assert_includes low, products(:taza)
    assert_includes low, products(:filtro)
    assert_not_includes low, products(:cafe)
  end
end