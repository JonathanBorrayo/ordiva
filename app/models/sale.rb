class Sale < ApplicationRecord
  IVA = BigDecimal("0.16")

  belongs_to :customer, optional: true
  belongs_to :user
  has_many :sale_items, dependent: :destroy
  has_many :stock_movements, dependent: :nullify

  enum :status, { pagada: 0, pendiente: 1, cancelada: 2 }
  enum :payment_method, { efectivo: 0, tarjeta: 1, transferencia: 2 }

  accepts_nested_attributes_for :sale_items, reject_if: ->(attrs) { attrs["product_id"].blank? }

  validate :must_have_items
  validate :stock_available, on: :create

  before_validation :compute_totals, on: :create
  after_create :assign_number
  after_create :discount_stock

  scope :effective, -> { where.not(status: :cancelada) }

  def cancel!(by:)
    raise ArgumentError, "La venta ya está cancelada" if cancelada?

    transaction do
      sale_items.each do |item|
        stock_movements.create!(product: item.product, kind: :entrada, quantity: item.quantity,
                                reason: "Cancelación #{number}", user: by)
      end
      update!(status: :cancelada)
    end
  end

  def items_count = sale_items.sum(&:quantity)

  private

  def compute_totals
    sale_items.each do |item|
      item.unit_price = item.product&.sale_price || 0
      item.line_total = item.unit_price * item.quantity.to_i
    end
    self.total = sale_items.sum(&:line_total)
    self.subtotal = (total / (1 + IVA)).round(2)
    self.tax = total - subtotal
  end

  def must_have_items
    errors.add(:base, "Agrega al menos un producto") if sale_items.empty?
  end

  def stock_available
    sale_items.group_by(&:product).each do |product, items|
      next unless product
      wanted = items.sum { |i| i.quantity.to_i }
      if wanted > product.stock
        errors.add(:base, "No hay suficiente #{product.name}: pediste #{wanted} y quedan #{product.stock}")
      end
    end
  end

  def assign_number
    update_column(:number, format("V-%04d", id))
  end

  def discount_stock
    sale_items.each do |item|
      stock_movements.create!(product: item.product, kind: :salida, quantity: item.quantity,
                              reason: "Venta #{number}", user: user)
    end
  end
end