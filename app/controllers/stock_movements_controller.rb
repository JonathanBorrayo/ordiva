class StockMovementsController < ApplicationController
  def index
    @movements = StockMovement.includes(:product, :user).order(created_at: :desc)
    @movements = @movements.where(kind: params[:kind]) if StockMovement.kinds.key?(params[:kind])
    if params[:q].present?
      term = "%#{StockMovement.sanitize_sql_like(params[:q])}%"
      @movements = @movements.joins(:product)
        .where("products.name ILIKE :t OR products.sku ILIKE :t OR stock_movements.reason ILIKE :t", t: term)
    end
    @movements = @movements.where(created_at: period_range) if period_range
    @movements = @movements.limit(100)

    week = StockMovement.where(created_at: 7.days.ago..)
    @week_in = week.entrada.sum(:quantity)
    @week_out = week.salida.sum(:quantity)
    @week_adjustments = week.ajuste.count
  end

  def new
    kind = params[:kind].presence_in(StockMovement.kinds.keys) || "entrada"
    @movement = StockMovement.new(product_id: params[:product_id], kind: kind)
  end

  def create
    @movement = StockMovement.new(movement_params.merge(user: current_user))

    if @movement.ajuste? && !current_user.administrador?
      return redirect_to stock_movements_path, alert: "Solo un administrador puede hacer ajustes."
    end

    if @movement.save
      redirect_to @movement.product, notice: "Movimiento registrado. Existencias: #{@movement.product.stock}."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def movement_params
    params.expect(stock_movement: %i[product_id kind quantity reason])
  end

  def period_range
    case params[:period]
    when "today" then Time.current.all_day
    when "7d" then 7.days.ago..
    when "30d" then 30.days.ago..
    end
  end
end