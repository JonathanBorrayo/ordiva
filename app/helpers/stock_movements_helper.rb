module StockMovementsHelper
  KIND_STYLES = {
    "entrada" => ["Entrada", "bg-blue-50 text-blue-700"],
    "salida"  => ["Salida",  "bg-orange-50 text-orange-700"],
    "ajuste"  => ["Ajuste",  "bg-violet-50 text-violet-700"]
  }.freeze

  def kind_badge(movement)
    label, classes = KIND_STYLES[movement.kind]
    tag.span(label, class: "rounded-full px-2.5 py-0.5 text-xs font-medium #{classes}")
  end

  def signed_quantity_tag(movement)
    q = movement.signed_quantity
    tag.span(q.positive? ? "+#{q}" : q.to_s,
             class: "font-semibold #{q.positive? ? 'text-emerald-700' : 'text-orange-700'}")
  end

  def product_options_for_movements
    Product.where(active: true).order(:name).map { |p| ["#{p.name} (#{p.sku}) · #{p.stock} en stock", p.id] }
  end
end