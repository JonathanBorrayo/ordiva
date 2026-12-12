require "test_helper"

class ReportsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    sign_in users(:empleado)
    Sale.create!(user: users(:empleado), customer: customers(:mariana),
                 sale_items_attributes: [ { product_id: products(:cafe).id, quantity: 2 } ])
  end

  test "muestra los reportes" do
    get reports_url
    assert_response :success
    assert_select "h1", "Reportes"
    assert_select "svg[aria-label=?]", "Entradas y salidas de inventario por semana"
  end

  test "acepta rangos personalizados" do
    get reports_url(desde: 1.month.ago.to_date.iso8601, hasta: Date.current.iso8601)
    assert_response :success
  end

  test "exporta las ventas en CSV" do
    get sales_reports_url(format: :csv, rango: "mes")
    assert_response :success
    assert_equal "text/csv", response.media_type
    rows = CSV.parse(response.body.delete_prefix("﻿"))
    assert_equal "Número", rows.first.first
    assert_equal 2, rows.size
    assert_equal customers(:mariana).name, rows.last[2]
    assert_equal "378.0", rows.last[8]
  end

  test "exporta el inventario en CSV" do
    get inventory_reports_url(format: :csv)
    assert_response :success
    rows = CSV.parse(response.body.delete_prefix("﻿"))
    assert_equal Product.count + 1, rows.size
  end
end
