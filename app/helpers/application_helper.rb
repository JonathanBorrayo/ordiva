module ApplicationHelper
  def icon(path, classes: "size-[18px]")
    tag.svg(tag.path(d: path), class: classes, viewBox: "0 0 24 24", fill: "none",
            stroke: "currentColor", "stroke-width": 2, "stroke-linecap": "round",
            "stroke-linejoin": "round", "aria-hidden": true)
  end

  def money(amount)
    number_to_currency(amount, unit: "$", separator: ".", delimiter: ",", format: "%u%n")
  end

  def nav_items
    [
      { label: "Panel", href: root_path, tint: "bg-blue-50 text-blue-700", icon: "M3 3h7v9H3zM14 3h7v5h-7zM14 12h7v9h-7zM3 16h7v5H3z" },
      { label: "Productos", href: products_path, tint: "bg-violet-50 text-violet-700", icon: "M21 8l-9-5-9 5 9 5 9-5zM3 8v8l9 5 9-5V8" },
      { label: "Movimientos", href: stock_movements_path, tint: "bg-emerald-50 text-emerald-700", icon: "M7 4v16M3 8l4-4 4 4M17 20V4M13 16l4 4 4-4" },
      { label: "Ventas", href: sales_path, tint: "bg-orange-50 text-orange-700", icon: "M6 2l-3 4v14a2 2 0 002 2h14a2 2 0 002-2V6l-3-4zM3 6h18M16 10a4 4 0 01-8 0" },
      { label: "Clientes", href: customers_path, tint: "bg-pink-50 text-pink-700", icon: "M16 21v-2a4 4 0 00-4-4H6a4 4 0 00-4 4v2M9 11a4 4 0 100-8 4 4 0 000 8z" },
      { label: "Reportes", href: reports_path, tint: "bg-amber-50 text-amber-700", icon: "M3 3v18h18M8 17V11M13 17V7M18 17v-4" }
    ].map do |item|
      active = if item[:href] == "#" then false
               elsif item[:href] == root_path then current_page?(root_path)
               else request.path.start_with?(item[:href])
               end
      item.merge(active: active)
    end
  end
end