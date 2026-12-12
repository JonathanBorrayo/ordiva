require "test_helper"

class SalesStatsTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  def sell(product, quantity, at:)
    sale = Sale.create!(user: users(:empleado),
                        sale_items_attributes: [ { product_id: products(product).id, quantity: quantity } ])
    sale.update_column(:created_at, at)
    sale
  end

  test "suma por día y rellena con ceros los días sin ventas" do
    travel_to Time.zone.local(2026, 12, 11, 12) do
      sell(:cafe, 1, at: Time.zone.local(2026, 12, 11, 10))
      sell(:cafe, 2, at: Time.zone.local(2026, 12, 9, 18))
      stats = SalesStats.new("7d")

      assert_equal 7, stats.current_series.size
      assert_equal Date.new(2026, 12, 5), stats.current_series.first.first
      assert_equal BigDecimal("189"), stats.current_series.last.last
      assert_equal BigDecimal("378"), stats.current_series.to_h[Date.new(2026, 12, 9)]
      assert_equal 0, stats.current_series.to_h[Date.new(2026, 12, 10)]
      assert_equal BigDecimal("567"), stats.current_total
    end
  end

  test "usa la hora de México: una venta a las 11 pm cuenta en ese día" do
    travel_to Time.zone.local(2026, 12, 11, 12) do
      sell(:taza, 1, at: Time.zone.local(2026, 12, 10, 23, 30))
      assert_equal BigDecimal("95"), SalesStats.new("7d").current_series.to_h[Date.new(2026, 12, 10)]
    end
  end

  test "compara con el periodo anterior y no cuenta canceladas" do
    travel_to Time.zone.local(2026, 12, 11, 12) do
      sell(:cafe, 1, at: 2.days.ago)
      sell(:cafe, 1, at: 9.days.ago)
      sell(:cafe, 1, at: 10.days.ago)
      sell(:cafe, 5, at: 1.day.ago).cancel!(by: users(:admin))
      stats = SalesStats.new("7d")

      assert_equal BigDecimal("189"), stats.current_total
      assert_equal BigDecimal("378"), stats.previous_total
      assert_equal BigDecimal("-50"), stats.change_percent
    end
  end

  test "agrupa por mes en 12 meses y usa 30 días si el periodo no existe" do
    travel_to Time.zone.local(2026, 12, 11, 12) do
      sell(:cafe, 1, at: Time.zone.local(2026, 3, 4, 12))
      stats = SalesStats.new("12m")

      assert_equal 12, stats.current_series.size
      assert_equal Date.new(2026, 1, 1), stats.current_series.first.first
      assert_equal BigDecimal("189"), stats.current_series.to_h[Date.new(2026, 3, 1)]
      assert_equal "30d", SalesStats.new("hack").period
    end
  end

  test "sin ventas en el periodo anterior no hay porcentaje" do
    assert_nil SalesStats.new("7d").change_percent
  end
end
