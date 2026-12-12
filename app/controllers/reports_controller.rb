require "csv"

class ReportsController < ApplicationController
  def index
    @report = build_report
  end

  def sales
    report = build_report
    sales = report.sales.includes(:customer, :user, :sale_items).order(:created_at)

    csv = generate_csv(%w[Número Fecha Cliente Vendedor Pago Artículos Subtotal IVA Total]) do |rows|
      sales.each do |sale|
        rows << [ sale.number, I18n.l(sale.created_at, format: "%Y-%m-%d %H:%M"), sale.customer&.name || "Público general",
                  sale.user.name, sale.payment_method, sale.sale_items.sum(&:quantity), sale.subtotal, sale.tax, sale.total ]
      end
    end

    send_data csv, filename: "ordiva-ventas-#{report.from}-a-#{report.to}.csv", type: "text/csv; charset=utf-8"
  end

  def inventory
    products = Product.includes(:category, :supplier).order(:name)

    csv = generate_csv(%w[SKU Producto Categoría Proveedor Stock Mínimo Costo Precio Valor Activo]) do |rows|
      products.each do |product|
        rows << [ product.sku, product.name, product.category.name, product.supplier&.name, product.stock, product.min_stock,
                  product.cost_price, product.sale_price, product.stock * product.cost_price, product.active? ? "Sí" : "No" ]
      end
    end

    send_data csv, filename: "ordiva-inventario-#{Date.current}.csv", type: "text/csv; charset=utf-8"
  end

  private

  def build_report
    SalesReport.new(preset: params[:rango], from: params[:desde], to: params[:hasta])
  end

  # El BOM al inicio hace que Excel muestre bien los acentos
  def generate_csv(headers)
    "﻿" + CSV.generate do |csv|
      csv << headers
      yield csv
    end
  end
end
