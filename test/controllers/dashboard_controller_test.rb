require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "pide iniciar sesión" do
    get root_url
    assert_redirected_to new_user_session_url
  end

  test "muestra el panel con sesión iniciada" do
    sign_in users(:empleado)
    get root_url
    assert_response :success
  end
end