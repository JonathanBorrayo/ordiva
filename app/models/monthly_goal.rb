class MonthlyGoal < ApplicationRecord
  before_validation { self.month = month&.beginning_of_month }

  validates :month, presence: true, uniqueness: true
  validates :amount, numericality: { greater_than: 0 }

  def self.for(date = Date.current)
    find_by(month: date.beginning_of_month)
  end
end
