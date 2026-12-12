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
# ---------------------------------------------------------------------------
# Datos de demo: proveedores, más productos, clientes y ~2 meses de ventas.
# Uso: primero regístrate en la app (quedas como administrador) y luego corre
#   bin/rails db:seed                 (local)
#   heroku run bin/rails db:seed      (Heroku)
# ---------------------------------------------------------------------------
admin = User.administrador.order(:id).first
abort "Primero regístrate en la app para crear al administrador y vuelve a correr db:seed." unless admin

# Los correos de stock bajo no se envían mientras se cargan los datos
ActiveJob::Base.queue_adapter = :test

demo = User.find_or_create_by!(email: "demo@ordiva.app") do |user|
  user.name = "Usuario demo"
  user.password = ENV.fetch("DEMO_PASSWORD", "demo1234")
  user.role = :empleado
end

tostadores = Supplier.find_or_create_by!(name: "Tostadores del Sur") { |s| s.email = "ventas@tostadores.mx" }
ceramica   = Supplier.find_or_create_by!(name: "Cerámica Tonalá") { |s| s.email = "pedidos@ceramicatonala.mx" }
papeleria  = Supplier.find_or_create_by!(name: "Distribuidora Central") { |s| s.phone = "33 1234 5678" }

[
  ["Café en grano 1 kg", "CAF-1000", abarrotes, tostadores, 260, 420, 15],
  ["Chocolate de mesa", "CHO-250", abarrotes, papeleria, 35, 68, 20],
  ["Galletas de avena", "GAL-200", abarrotes, papeleria, 22, 45, 25],
  ["Termo acero 500 ml", "TER-500", accesorios, papeleria, 150, 289, 8],
  ["Molino manual", "MOL-001", accesorios, tostadores, 280, 499, 5],
  ["Plato hondo artesanal", "PLA-001", hogar, ceramica, 60, 129, 10],
  ["Jarra de barro 1 L", "JAR-001", hogar, ceramica, 90, 179, 6]
].each do |name, sku, category, supplier, cost, price, min|
  Product.find_or_create_by!(sku: sku) do |p|
    p.assign_attributes(name: name, category: category, supplier: supplier, cost_price: cost, sale_price: price, min_stock: min)
  end
end
Product.where(sku: %w[CAF-500 TEV-020]).update_all(supplier_id: tostadores.id)
Product.where(sku: "TAZ-001").update_all(supplier_id: ceramica.id)

customers = [
  ["Mariana López", "mariana@example.com", :frecuente],
  ["Cafetería La Esquina", "compras@laesquina.mx", :mayorista],
  ["Jorge Ramírez", "jorge.r@example.com", :regular],
  ["Ana Torres", "ana.torres@example.com", :frecuente],
  ["Restaurante El Patio", "admin@elpatio.mx", :mayorista],
  ["Luis Hernández", nil, :regular]
].map do |name, email, segment|
  Customer.find_or_create_by!(name: name) { |c| c.assign_attributes(email: email, segment: segment) }
end

if Sale.none?
  srand(2026)
  products = Product.where(active: true).to_a

  # Compra grande al proveedor hace 2 meses para tener existencias
  products.each do |product|
    movement = product.stock_movements.create!(kind: :entrada, quantity: 300, reason: "Compra a proveedor", user: admin)
    movement.update_columns(created_at: 62.days.ago, updated_at: 62.days.ago)
  end

  60.downto(0) do |days_ago|
    rand(1..4).times do
      time = days_ago.days.ago.change(hour: rand(9..20), min: rand(0..59))
      next if time > Time.current

      items = products.sample(rand(1..3)).map { |product| { product_id: product.id, quantity: rand(1..4) } }
      sale = Sale.create!(user: [admin, demo].sample, customer: (customers.sample if rand < 0.6),
                          payment_method: Sale.payment_methods.keys.sample, sale_items_attributes: items)
      sale.update_columns(created_at: time, updated_at: time)
      sale.stock_movements.update_all(created_at: time, updated_at: time)
    end
  end

  # Dejar un par de productos con stock bajo para ver las alertas
  { "FIL-100" => 3, "TEV-020" => 8 }.each do |sku, target|
    product = Product.find_by!(sku: sku)
    next if product.stock <= target

    product.stock_movements.create!(kind: :ajuste, quantity: target - product.stock, reason: "Conteo físico", user: admin)
  end
end

MonthlyGoal.find_or_create_by!(month: Date.current.beginning_of_month) { |goal| goal.amount = 40_000 }

puts "Listo: #{Product.count} productos, #{Customer.count} clientes, #{Sale.count} ventas. Demo: demo@ordiva.app"
