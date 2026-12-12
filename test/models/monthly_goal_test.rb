require "test_helper"

class MonthlyGoalTest < ActiveSupport::TestCase
  test "guarda siempre el primer día del mes" do
    goal = MonthlyGoal.create!(month: Date.new(2026, 12, 15), amount: 50_000)
    assert_equal Date.new(2026, 12, 1), goal.month
    assert_equal goal, MonthlyGoal.for(Date.new(2026, 12, 31))
  end

  test "la meta debe ser mayor a cero" do
    assert_not MonthlyGoal.new(month: Date.current, amount: 0).valid?
  end

  test "solo una meta por mes" do
    MonthlyGoal.create!(month: Date.current, amount: 1000)
    assert_not MonthlyGoal.new(month: Date.current, amount: 2000).valid?
  end
end
