module ProductsHelper
  def stock_badge(product)
    label, classes =
      if !product.active? then ["Inactivo", "bg-gray-100 text-gray-700"]
      elsif product.stock.zero? then ["Agotado", "bg-red-50 text-red-700"]
      elsif product.low_stock? then ["Stock bajo", "bg-orange-50 text-orange-800"]
      else ["En stock", "bg-emerald-50 text-emerald-800"]
      end
    tag.span(label, class: "rounded-full px-2.5 py-0.5 text-xs font-medium #{classes}")
  end
end