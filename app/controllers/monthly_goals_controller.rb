class MonthlyGoalsController < ApplicationController
  before_action :require_admin!

  def update
    goal = MonthlyGoal.find_or_initialize_by(month: Date.current.beginning_of_month)

    if goal.update(params.expect(monthly_goal: [ :amount ]))
      redirect_to root_path, notice: "Meta del mes guardada."
    else
      redirect_to root_path, alert: goal.errors.full_messages.to_sentence
    end
  end
end
