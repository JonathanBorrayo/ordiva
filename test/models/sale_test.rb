require "test_helper"

class SaleTest < ActiveSupport::TestCase
  def build_sale(items)
    Sale.new(user: users(:empleado), customer: customers(:mariana),
             sale_items_attributes: items.map { |product, qty| { product_id: products(product).id, quantity: qty } })
  end

  test "calcula totales con IVA incluido y descuenta inventario" do
    sale = build_sale([ [ :cafe, 2 ], [ :taza, 1 ] ]) # 2 x 189 + 95 = 473
    assert sale.save
    assert_equal BigDecimal("473"), sale.total
    assert_equal BigDecimal("407.76"), sale.subtotal
    assert_equal BigDecimal("65.24"), sale.tax
    assert_equal 48, products(:cafe).reload.stock
    assert_equal 11, products(:taza).reload.stock
    assert_match(/\AV-\d{4}\z/, sale.number)
    assert_equal 2, sale.stock_movements.count
  end

  test "toma el precio del producto, no del formulario" do
    sale = build_sale([ [ :cafe, 1 ] ])
    sale.sale_items.first.unit_price = 1
    sale.save!
    assert_equal BigDecimal("189"), sale.sale_items.first.unit_price
  end

  test "no permite vender más de lo que hay" do
    sale = build_sale([ [ :taza, 13 ] ])
    assert_not sale.save
    assert_includes sale.errors[:base].join, "No hay suficiente Taza cerámica blanca"
    assert_equal 12, products(:taza).reload.stock
  end

  test "suma el mismo producto en varias líneas" do
    assert_not build_sale([ [ :taza, 7 ], [ :taza, 6 ] ]).save
  end

  test "necesita al menos un producto" do
    assert_not build_sale([]).save
  end

  test "cancelar regresa las existencias" do
    sale = build_sale([ [ :cafe, 5 ] ])
    sale.save!
    sale.cancel!(by: users(:admin))
    assert sale.cancelada?
    assert_equal 50, products(:cafe).reload.stock
  end
end