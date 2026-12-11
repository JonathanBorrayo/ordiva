require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  test "un empleado ve la lista de productos" do
    sign_in users(:empleado)
    get products_url
    assert_response :success
  end

  test "un empleado no puede crear productos" do
    sign_in users(:empleado)
    get new_product_url
    assert_redirected_to root_url
  end

  test "el administrador crea un producto con existencia inicial" do
    sign_in users(:admin)
    assert_difference [ "Product.count", "StockMovement.count" ], 1 do
      post products_url, params: { product: {
        name: "Molinillo manual", sku: "MOL-002", category_id: categories(:abarrotes).id,
        cost_price: 390, sale_price: 690, min_stock: 5, initial_stock: 8
      } }
    end
    product = Product.find_by!(sku: "MOL-002")
    assert_equal 8, product.stock
    assert_redirected_to product_url(product)
  end

  test "no se puede cambiar el stock desde el formulario" do
    sign_in users(:admin)
    patch product_url(products(:cafe)), params: { product: { stock: 999 } }
    assert_equal 50, products(:cafe).reload.stock
  end
end