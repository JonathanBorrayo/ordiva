require "test_helper"

class CustomersControllerTest < ActionDispatch::IntegrationTest
  test "busca clientes por nombre" do
    sign_in users(:empleado)
    get customers_url, params: { q: "mariana" }
    assert_response :success
    assert_match "Mariana López", response.body
    assert_no_match "Café La Esquina", response.body
  end

  test "un empleado puede registrar clientes" do
    sign_in users(:empleado)
    assert_difference "Customer.count", 1 do
      post customers_url, params: { customer: { name: "Lucía Torres", segment: "regular" } }
    end
    assert_redirected_to customer_url(Customer.last)
  end

  test "un empleado no puede eliminar clientes" do
    sign_in users(:empleado)
    assert_no_difference "Customer.count" do
      delete customer_url(customers(:mariana))
    end
  end
end