require "test_helper"

class StockMovementsControllerTest < ActionDispatch::IntegrationTest
  test "un empleado registra una salida a su nombre" do
    sign_in users(:empleado)
    post stock_movements_url, params: { stock_movement: {
      product_id: products(:cafe).id, kind: "salida", quantity: 5, reason: "Venta"
    } }
    assert_redirected_to product_url(products(:cafe))
    assert_equal 45, products(:cafe).reload.stock
    assert_equal users(:empleado), StockMovement.last.user
  end

  test "un empleado no puede hacer ajustes" do
    sign_in users(:empleado)
    assert_no_difference "StockMovement.count" do
      post stock_movements_url, params: { stock_movement: {
        product_id: products(:cafe).id, kind: "ajuste", quantity: -5
      } }
    end
    assert_redirected_to stock_movements_url
  end

  test "una salida inválida vuelve a mostrar el formulario" do
    sign_in users(:empleado)
    post stock_movements_url, params: { stock_movement: {
      product_id: products(:filtro).id, kind: "salida", quantity: 1
    } }
    assert_response :unprocessable_entity
  end
end