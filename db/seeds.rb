abarrotes  = Category.find_or_create_by!(name: "Abarrotes")
accesorios = Category.find_or_create_by!(name: "Accesorios")
hogar      = Category.find_or_create_by!(name: "Hogar")

[
  ["Café molido 500 g", "CAF-500", abarrotes, 120, 189, 20, 132],
  ["Té verde 20 sobres", "TEV-020", abarrotes, 38, 72, 20, 5],
  ["Filtro de papel x100", "FIL-100", accesorios, 30, 65, 30, 0],
  ["Prensa francesa 1 L", "PRE-010", accesorios, 310, 540, 10, 41],
  ["Taza cerámica blanca", "TAZ-001", hogar, 48, 95, 15, 8]
].each do |name, sku, category, cost, price, min, stock|
  product = Product.find_or_create_by!(sku: sku) do |p|
    p.assign_attributes(name: name, category: category, cost_price: cost, sale_price: price, min_stock: min)
  end
  if stock.positive? && product.stock_movements.none?
    product.stock_movements.create!(kind: :entrada, quantity: stock, reason: "Existencia inicial")
  end
end