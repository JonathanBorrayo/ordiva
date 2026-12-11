class CategoriesController < ApplicationController
  before_action :require_admin!
  before_action :set_category, only: %i[edit update destroy]

  def index
    @categories = Category.left_joins(:products)
                          .select("categories.*, COUNT(products.id) AS products_count")
                          .group(:id).order(:name)
    @category = Category.new
  end

  def create
    category = Category.new(category_params)
    if category.save
      redirect_to categories_path, notice: "Categoría creada."
    else
      redirect_to categories_path, alert: category.errors.full_messages.to_sentence
    end
  end

  def edit; end

  def update
    if @category.update(category_params)
      redirect_to categories_path, notice: "Categoría actualizada."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @category.destroy
      redirect_to categories_path, notice: "Categoría eliminada."
    else
      redirect_to categories_path, alert: "No se puede eliminar: tiene productos."
    end
  end

  private

  def set_category = @category = Category.find(params[:id])
  def category_params = params.expect(category: [:name])
end