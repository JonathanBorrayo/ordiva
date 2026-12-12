class SalesReport
  PRESETS = {
    "mes"        => "Este mes",
    "mes_pasado" => "Mes pasado",
    "30d"        => "Últimos 30 días",
    "anio"       => "Este año"
  }.freeze

  attr_reader :preset, :from, :to

  def initialize(preset: nil, from: nil, to: nil, today: Date.current)
    custom_from, custom_to = parse_date(from), parse_date(to)

    if custom_from && custom_to && custom_from <= custom_to
      @preset, @from, @to = "personalizado", custom_from, [ custom_to, today ].min
    else
      @preset = PRESETS.key?(preset) ? preset : "mes"
      @from, @to = preset_range(@preset, today)
    end
  end

  def range = from.beginning_of_day..to.end_of_day
  def length = (to - from).to_i + 1
  def previous_from = from - length
  def previous_range = previous_from.beginning_of_day..(from - 1).end_of_day

  def sales = Sale.effective.where(created_at: range)

  # KPIs con el periodo anterior para comparar: { total: [actual, anterior], ... }
  def kpis
    @kpis ||= {
      total: [ sales.sum(:total), previous_sales.sum(:total) ],
      count: [ sales.count, previous_sales.count ],
      average: [ average(sales), average(previous_sales) ],
      units: [ units(sales), units(previous_sales) ]
    }
  end

  def daily = @daily ||= daily_series(from, length)
  def previous_daily = @previous_daily ||= daily_series(previous_from, length)

  def daily_counts
    counts = sales.pluck(:created_at).map { |time| time.in_time_zone.to_date }.tally
    (from..to).map { |date| counts.fetch(date, 0) }
  end

  def daily_units
    units = Hash.new(0)
    sales.joins(:sale_items).pluck(:created_at, "sale_items.quantity")
         .each { |time, quantity| units[time.in_time_zone.to_date] += quantity }
    (from..to).map { |date| units[date] }
  end

  def daily_averages
    daily.zip(daily_counts).map { |(_, total), count| count.zero? ? 0 : total / count }
  end

  # Barras por día si el rango es de un mes o menos; si no, por mes
  def bars_unit = length <= 31 ? :day : :month

  def bars
    return daily if bars_unit == :day

    daily.group_by { |date, _| date.beginning_of_month }.map { |month, rows| [ month, rows.sum(&:last) ] }
  end

  # [[categoría, total]] de mayor a menor; después de 5 se agrupa en "Otras"
  def by_category
    rows = items.joins(product: :category).group("categories.name").sum(:line_total).sort_by { |_, total| -total }
    return rows if rows.size <= 6

    rows.first(5) + [ [ "Otras", rows.drop(5).sum { |_, total| total } ] ]
  end

  # [[producto, unidades, total]]
  def top_products(limit = 10)
    items.joins(:product).group("products.name")
         .order(Arel.sql("SUM(sale_items.quantity) DESC"))
         .limit(limit)
         .pluck("products.name", Arel.sql("SUM(sale_items.quantity)"), Arel.sql("SUM(sale_items.line_total)"))
  end

  # [[cliente, compras, total]]
  def top_customers(limit = 5)
    sales.joins(:customer).group("customers.id")
         .order(Arel.sql("SUM(sales.total) DESC"))
         .limit(limit)
         .pluck(Arel.sql("MIN(customers.name)"), Arel.sql("COUNT(*)"), Arel.sql("SUM(sales.total)"))
  end

  # Foto de hoy, no depende de las fechas
  def inventory_health
    active = Product.where(active: true)
    sin_stock = active.where(stock: 0).count
    bajo = active.low_stock.where("stock > 0").count
    { sin_stock: sin_stock, bajo: bajo, normal: active.count - sin_stock - bajo }
  end

  # [[lunes de la semana, entradas, salidas]] en unidades
  def movements_by_week
    weeks = Hash.new { |hash, key| hash[key] = { "entrada" => 0, "salida" => 0 } }
    StockMovement.where(created_at: range, kind: %i[entrada salida])
                 .pluck(:created_at, :kind, :quantity).each do |time, kind, quantity|
      weeks[time.in_time_zone.to_date.beginning_of_week][kind] += quantity
    end

    week = from.beginning_of_week
    result = []
    while week <= to
      result << [ week, weeks[week]["entrada"], weeks[week]["salida"] ]
      week += 7
    end
    result
  end

  # { [día de la semana (1 = lunes ... 7 = domingo), hora] => [ventas, total] }
  def heatmap
    sales.pluck(:created_at, :total).each_with_object(Hash.new { |hash, key| hash[key] = [ 0, 0 ] }) do |(time, total), cells|
      local = time.in_time_zone
      cell = cells[[ local.to_date.cwday, local.hour ]]
      cell[0] += 1
      cell[1] += total
    end
  end

  private

  def previous_sales = Sale.effective.where(created_at: previous_range)
  def items = SaleItem.joins(:sale).merge(sales)

  def units(scope) = SaleItem.where(sale: scope).sum(:quantity)

  def average(scope)
    count = scope.count
    count.zero? ? 0 : (scope.sum(:total) / count).round(2)
  end

  def daily_series(start, days)
    finish = start + (days - 1)
    totals = Hash.new(BigDecimal("0"))
    Sale.effective.where(created_at: start.beginning_of_day..finish.end_of_day)
        .pluck(:created_at, :total).each { |time, total| totals[time.in_time_zone.to_date] += total }
    (start..finish).map { |date| [ date, totals[date] ] }
  end

  def preset_range(preset, today)
    case preset
    when "mes_pasado" then [ today.prev_month.beginning_of_month, today.prev_month.end_of_month ]
    when "30d"        then [ today - 29, today ]
    when "anio"       then [ today.beginning_of_year, today ]
    else                   [ today.beginning_of_month, today ]
    end
  end

  def parse_date(value)
    Date.iso8601(value.to_s)
  rescue Date::Error
    nil
  end
end
