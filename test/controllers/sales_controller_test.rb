require "test_helper"

class SalesControllerTest < ActionDispatch::IntegrationTest
  test "un empleado registra una venta" do
    sign_in users(:empleado)
    assert_difference "Sale.count", 1 do
      post sales_url, params: { sale: {
        customer_id: customers(:mariana).id, payment_method: "tarjeta", status: "pagada",
        sale_items_attributes: { "0" => { product_id: products(:cafe).id, quantity: 3 } }
      } }
    end
    sale = Sale.last
    assert_redirected_to sale_url(sale)
    assert_equal users(:empleado), sale.user
    assert_equal 47, products(:cafe).reload.stock
  end

  test "si no hay existencias vuelve al formulario con el error" do
    sign_in users(:empleado)
    post sales_url, params: { sale: {
      sale_items_attributes: { "0" => { product_id: products(:taza).id, quantity: 50 } }
    } }
    assert_response :unprocessable_entity
    assert_match "No hay suficiente", response.body
  end

  test "un empleado no puede cancelar ventas" do
    sign_in users(:admin)
    post sales_url, params: { sale: { sale_items_attributes: { "0" => { product_id: products(:cafe).id, quantity: 1 } } } }
    sale = Sale.last
    sign_out :user
    sign_in users(:empleado)
    patch cancel_sale_url(sale)
    assert sale.reload.pagada?
  end

  test "las pantallas cargan" do
    sign_in users(:admin)
    post sales_url, params: { sale: { sale_items_attributes: { "0" => { product_id: products(:cafe).id, quantity: 1 } } } }
    sale = Sale.last
    [ sales_url, new_sale_url, sale_url(sale), customer_url(customers(:mariana)) ].each do |url|
      get url
      assert_response :success, url
    end
  end
end