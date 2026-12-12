module SalesHelper
  STATUS_STYLES = {
    "pagada"    => ["Pagada", "bg-emerald-50 text-emerald-800"],
    "pendiente" => ["Pendiente", "bg-orange-50 text-orange-800"],
    "cancelada" => ["Cancelada", "bg-gray-100 text-gray-700"]
  }.freeze

  PAYMENT_LABELS = { "efectivo" => "Efectivo", "tarjeta" => "Tarjeta", "transferencia" => "Transferencia" }.freeze

  def sale_status_badge(sale)
    label, classes = STATUS_STYLES[sale.status]
    tag.span(label, class: "rounded-full px-2.5 py-0.5 text-xs font-medium #{classes}")
  end

  def payment_label(sale) = PAYMENT_LABELS[sale.payment_method]

  def payment_options = PAYMENT_LABELS.map { |key, label| [label, key] }

  def product_options_for_sale(selected = nil)
    products = Product.where(active: true).where("stock > 0").order(:name)
    options_for_select(
      products.map { |p| ["#{p.name} · #{money(p.sale_price)} · #{p.stock} disp.", p.id, { data: { price: p.sale_price } }] },
      selected
    )
  end
end