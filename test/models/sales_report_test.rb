require "test_helper"

class SalesReportTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  def sell(items, at:, customer: nil)
    sale = Sale.create!(user: users(:empleado), customer: customer,
                        sale_items_attributes: items.map { |product, qty| { product_id: products(product).id, quantity: qty } })
    sale.update_column(:created_at, at)
    sale
  end

  test "rangos predefinidos y personalizados" do
    today = Date.new(2026, 12, 11)
    assert_equal [ Date.new(2026, 12, 1), today ], SalesReport.new(today: today).then { [ _1.from, _1.to ] }
    assert_equal [ Date.new(2026, 11, 1), Date.new(2026, 11, 30) ], SalesReport.new(preset: "mes_pasado", today: today).then { [ _1.from, _1.to ] }
    assert_equal Date.new(2026, 11, 12), SalesReport.new(preset: "30d", today: today).from

    custom = SalesReport.new(from: "2026-10-01", to: "2026-10-15", today: today)
    assert_equal "personalizado", custom.preset
    assert_equal 15, custom.length
    assert_equal Date.new(2026, 9, 16), custom.previous_from

    assert_equal "mes", SalesReport.new(from: "basura", to: "2026-10-15", today: today).preset
    assert_equal "mes", SalesReport.new(from: "2026-10-15", to: "2026-10-01", today: today).preset
  end

  test "KPIs contra el periodo anterior, sin canceladas" do
    travel_to Time.zone.local(2026, 12, 11, 12) do
      sell([ [ :cafe, 2 ], [ :taza, 1 ] ], at: 1.day.ago)      # 473
      sell([ [ :cafe, 1 ] ], at: 2.days.ago)                   # 189
      sell([ [ :cafe, 1 ] ], at: 3.days.ago).cancel!(by: users(:admin))
      sell([ [ :taza, 2 ] ], at: Time.zone.local(2026, 11, 20, 12)) # periodo anterior: 190

      kpis = SalesReport.new.kpis
      assert_equal [ BigDecimal("662"), BigDecimal("190") ], kpis[:total]
      assert_equal [ 2, 1 ], kpis[:count]
      assert_equal [ BigDecimal("331"), BigDecimal("190") ], kpis[:average]
      assert_equal [ 4, 2 ], kpis[:units]
    end
  end

  test "series diarias y barras por día o por mes" do
    travel_to Time.zone.local(2026, 12, 11, 12) do
      sell([ [ :cafe, 2 ], [ :taza, 1 ] ], at: 1.day.ago) # 473
      sell([ [ :cafe, 1 ] ], at: 1.day.ago)               # 189
      report = SalesReport.new

      assert_equal 3 + 1, report.daily_units[9]
      assert_equal BigDecimal("331"), report.daily_averages[9]
      assert_equal 0, report.daily_averages[0]
      assert_equal :day, report.bars_unit
      assert_equal 11, report.bars.size

      year = SalesReport.new(preset: "anio")
      assert_equal :month, year.bars_unit
      assert_equal [ Date.new(2026, 12, 1), BigDecimal("662") ], year.bars.last
    end
  end

  test "categorías, productos y clientes" do
    travel_to Time.zone.local(2026, 12, 11, 12) do
      sell([ [ :cafe, 2 ], [ :taza, 3 ] ], at: 1.hour.ago, customer: customers(:mariana))
      sell([ [ :taza, 1 ] ], at: 2.hours.ago, customer: customers(:esquina))
      sell([ [ :taza, 1 ] ], at: 3.hours.ago)
      report = SalesReport.new

      assert_equal [ products(:taza).name, products(:cafe).name ], report.top_products.map(&:first)
      assert_equal 5, report.top_products.first[1]
      assert_equal customers(:mariana).name, report.top_customers.first.first
      assert_equal 2, report.top_customers.size
      assert_equal report.kpis[:total][0], report.by_category.sum { |_, total| total }
    end
  end

  test "salud del inventario, movimientos por semana y mapa de calor" do
    travel_to Time.zone.local(2026, 12, 11, 12) do # viernes
      sell([ [ :cafe, 3 ] ], at: Time.zone.local(2026, 12, 10, 18, 30)) # jueves 18 h
      report = SalesReport.new

      assert_equal({ sin_stock: 1, bajo: 0, normal: 2 }, report.inventory_health)
      week = report.movements_by_week.find { |monday, _, _| monday == Date.new(2026, 12, 7) }
      assert_equal 3, week[2]
      assert_equal [ 1, BigDecimal("567") ], report.heatmap[[ 4, 18 ]]
    end
  end
end
