class SalesController < ApplicationController
  before_action :require_admin!, only: :cancel
  before_action :set_sale, only: %i[show cancel]

  def index
    @sales = Sale.includes(:customer).order(created_at: :desc)
    @sales = @sales.where(status: params[:status]) if Sale.statuses.key?(params[:status])
    if params[:q].present?
      term = "%#{Sale.sanitize_sql_like(params[:q])}%"
      @sales = @sales.left_joins(:customer).where("sales.number ILIKE :t OR customers.name ILIKE :t", t: term)
    end
    @sales = @sales.limit(100)

    today = Sale.effective.where(created_at: Time.current.all_day)
    @today_total = today.sum(:total)
    @today_count = today.count
    @pending_total = Sale.pendiente.sum(:total)
  end

  def show
    @items = @sale.sale_items.includes(:product)
  end

  def new
    @sale = Sale.new(customer_id: params[:customer_id])
    @sale.sale_items.build
  end

  def create
    @sale = Sale.new(sale_params.merge(user: current_user))
    if @sale.save
      redirect_to @sale, notice: "Venta #{@sale.number} registrada."
    else
      @sale.sale_items.build if @sale.sale_items.empty?
      render :new, status: :unprocessable_entity
    end
  end

  def cancel
    if @sale.cancelada?
      redirect_to @sale, alert: "Esta venta ya estaba cancelada."
    else
      @sale.cancel!(by: current_user)
      redirect_to @sale, notice: "Venta cancelada. Las existencias regresaron al inventario."
    end
  end

  private

  def set_sale
    @sale = Sale.find(params[:id])
  end

  def sale_params
    params.expect(sale: [ :customer_id, :payment_method, :status, :notes,
                          sale_items_attributes: [ [ :product_id, :quantity ] ] ])
  end
end