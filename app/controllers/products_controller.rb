class ProductsController < ApplicationController
  before_action :require_admin!, except: %i[index show]
  before_action :set_product, only: %i[show edit update destroy]

  def index
    @categories = Category.order(:name)
    @products = Product.includes(:category).order(:name)
    if params[:q].present?
      term = "%#{Product.sanitize_sql_like(params[:q])}%"
      @products = @products.where("products.name ILIKE :t OR products.sku ILIKE :t", t: term)
    end
    @products = @products.where(category_id: params[:category_id]) if params[:category_id].present?
    @products = @products.low_stock.where("stock > 0") if params[:status] == "low"
    @products = @products.where(stock: 0) if params[:status] == "out"
  end

  def show
    @movements = @product.stock_movements.includes(:user).order(created_at: :desc).limit(10)
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params)
    initial = params.dig(:product, :initial_stock).to_i

    Product.transaction do
      @product.save!
      if initial.positive?
        @product.stock_movements.create!(kind: :entrada, quantity: initial,
                                         reason: "Existencia inicial", user: current_user)
      end
    end
    redirect_to @product, notice: "Producto creado."
  rescue ActiveRecord::RecordInvalid
    render :new, status: :unprocessable_entity
  end

  def edit; end

  def update
    if @product.update(product_params)
      redirect_to @product, notice: "Producto actualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @product.destroy
      redirect_to products_path, notice: "Producto eliminado."
    else
      redirect_to @product, alert: "No se puede eliminar porque tiene movimientos. Márcalo como inactivo."
    end
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.expect(product: %i[name sku description category_id supplier_id
                              cost_price sale_price min_stock active])
  end
end