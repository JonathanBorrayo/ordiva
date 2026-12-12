class DashboardController < ApplicationController
  def index
    active = Product.where(active: true)
    @products_count = active.count
    @inventory_value = active.sum("stock * cost_price")
    @low_stock_count = active.low_stock.count
    @low_stock = active.low_stock.order(:stock).limit(5)
    @movements_today = StockMovement.where(created_at: Time.current.all_day).count

    @stats = SalesStats.new(params[:periodo])
    @month_sold = SalesStats.month_total
    @goal = MonthlyGoal.for
  end
end
