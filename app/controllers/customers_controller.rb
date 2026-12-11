class CustomersController < ApplicationController
  before_action :require_admin!, only: :destroy
  before_action :set_customer, only: %i[show edit update destroy]

  def index
    @customers = Customer.order(:name)
    if params[:q].present?
      term = "%#{Customer.sanitize_sql_like(params[:q])}%"
      @customers = @customers.where("name ILIKE :t OR email ILIKE :t OR phone ILIKE :t", t: term)
    end
    @customers = @customers.where(segment: params[:segment]) if Customer.segments.key?(params[:segment])
  end

  def show; end

  def new
    @customer = Customer.new
  end

  def create
    @customer = Customer.new(customer_params)
    if @customer.save
      redirect_to @customer, notice: "Cliente creado."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @customer.update(customer_params)
      redirect_to @customer, notice: "Cliente actualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @customer.destroy
      redirect_to customers_path, notice: "Cliente eliminado."
    else
      redirect_to @customer, alert: "No se puede eliminar este cliente."
    end
  end

  private

  def set_customer
    @customer = Customer.find(params[:id])
  end

  def customer_params
    params.expect(customer: %i[name email phone tax_id segment notes])
  end
end