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
    assert_select "turbo-frame#sales_trend svg"
    assert_select "h2", /Meta de/
  end

  test "cambia de periodo" do
    sign_in users(:empleado)
    get root_url(periodo: "12m")
    assert_response :success
    assert_select "a.font-medium", "12 meses"
  end

  test "el administrador guarda la meta del mes" do
    sign_in users(:admin)
    patch monthly_goal_url, params: { monthly_goal: { amount: "50000" } }
    assert_redirected_to root_url
    assert_equal BigDecimal("50000"), MonthlyGoal.for.amount

    patch monthly_goal_url, params: { monthly_goal: { amount: "60000" } }
    assert_equal 1, MonthlyGoal.count
    assert_equal BigDecimal("60000"), MonthlyGoal.for.amount

    get root_url
    assert_select "svg[aria-label=?]", "0% de la meta mensual"
  end

  test "un empleado no puede cambiar la meta" do
    sign_in users(:empleado)
    patch monthly_goal_url, params: { monthly_goal: { amount: "50000" } }
    assert_redirected_to root_url
    assert_nil MonthlyGoal.for
  end
end
