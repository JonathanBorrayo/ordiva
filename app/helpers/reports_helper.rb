module ReportsHelper
  HEAT_COLORS = %w[#F3F4F6 #DCEAFB #A9CBF4 #6AA5EA #257DE0 #1A5BA6].freeze
  WEEKDAYS = %w[Lun Mar Mié Jue Vie Sáb Dom].freeze
  HOUR_BLOCKS = [ 8, 10, 12, 14, 16, 18, 20 ].freeze # bloques de 2 horas: 8–10 ... 20–22
  DONUT_COLORS = [ ChartsHelper::CHART_BLUE, ChartsHelper::CHART_ORANGE, ChartsHelper::CHART_GREEN, "#F2A900", "#8B5CF6", "#9CA3AF" ].freeze

  # Todas las gráficas de la página usan este tamaño para verse iguales dentro de las tarjetas
  CHART_WIDTH, CHART_HEIGHT = 360, 200

  def percent_change(current, previous)
    return nil if previous.to_d.zero?

    ((current.to_d - previous.to_d) / previous.to_d * 100).round(1)
  end

  # Línea pequeña sin ejes para los indicadores
  def sparkline(values, color: ChartsHelper::CHART_BLUE)
    width, height = 120, 32
    values = values.map(&:to_f)
    max = [ values.max.to_f, 1 ].max
    step = width.to_f / [ values.size - 1, 1 ].max
    points = values.each_with_index.map { |v, i| "#{(i * step).round(1)},#{(height - 2 - (height - 4) * v / max).round(1)}" }.join(" ")

    tag.svg(viewBox: "0 0 #{width} #{height}", class: "h-8 w-28 shrink-0", "aria-hidden": true) do
      tag.polyline(points: points, fill: "none", stroke: color, "stroke-width": 2, "stroke-linejoin": "round")
    end
  end

  # Barras horizontales en HTML: rows = [[etiqueta, valor, texto a la derecha]]
  def bar_list(rows, empty: "Sin datos en este periodo.", color: ChartsHelper::CHART_GREEN)
    return tag.p(empty, class: "text-sm text-gray-500") if rows.empty?

    max = rows.map { |_, value, _| value.to_f }.max
    tag.ul(class: "flex flex-col gap-3.5 text-sm") do
      safe_join(rows.map do |label, value, text|
        width = max.positive? ? (value.to_f / max * 100).round(1) : 0
        tag.li(title: "#{label}: #{text}") do
          safe_join([
            tag.div(class: "flex justify-between gap-2") { safe_join([ tag.span(label, class: "truncate"), tag.span(text, class: "shrink-0 text-gray-500") ]) },
            tag.div(class: "mt-1.5 h-2.5 rounded-full bg-gray-100") { tag.div(class: "h-2.5 rounded-full", style: "width: #{width}%; background: #{color}") }
          ])
        end
      end)
    end
  end

  # Barras verticales de ventas por día (o por mes en rangos largos)
  def sales_bar_chart(series, unit:)
    width, height = CHART_WIDTH, CHART_HEIGHT
    left, right, top, bottom = 44, 16, 12, 28
    max = nice_max(series.map { |_, total| total.to_f }.max)
    slot = (width - left - right).to_f / series.size
    bar = [ [ slot * 0.65, 2 ].max, 28 ].min
    y = ->(value) { (top + (height - top - bottom) * (1 - value.to_f / max)).round(1) }
    base = height - bottom
    every = (series.size / 5.0).ceil

    bars = series.each_with_index.map do |(date, total), i|
      center = left + slot * i + slot / 2
      tag.g do
        safe_join([
          tag.title("#{chart_date(date, unit)}: #{money(total)}"),
          tag.rect(x: center - bar / 2, y: y.(total), width: bar, height: [ base - y.(total), 0 ].max, rx: [ bar / 4, 3 ].min, fill: ChartsHelper::CHART_BLUE),
          ((series.size - 1 - i) % every == 0 ? axis_label(chart_date(date, unit), center, height) : nil)
        ].compact)
      end
    end

    tag.svg(viewBox: "0 0 #{width} #{height}", class: "h-auto w-full", role: "img", "aria-label": "Ventas por #{unit == :day ? "día" : "mes"}") do
      safe_join(chart_grid(max, y, left, width - right) { |value| chart_money(value) } + bars)
    end
  end

  # Barras agrupadas por semana: entradas (verde) y salidas (naranja), un solo eje de unidades
  def weekly_movements_chart(weeks)
    width, height = CHART_WIDTH, CHART_HEIGHT
    left, right, top, bottom = 40, 8, 12, 28
    max = nice_max([ weeks.flat_map { |_, inputs, outputs| [ inputs, outputs ] }.max.to_i, 1 ].max)
    slot = (width - left - right).to_f / weeks.size
    bar = [ [ (slot - 8) / 2, 2 ].max, 18 ].min
    y = ->(value) { (top + (height - top - bottom) * (1 - value.to_f / max)).round(1) }
    base = height - bottom
    every = (weeks.size / 5.0).ceil

    bars = weeks.each_with_index.map do |(week, inputs, outputs), i|
      center = left + slot * i + slot / 2
      tag.g do
        safe_join([
          tag.title("Semana del #{l(week, format: "%-d %b")}: #{inputs} entradas, #{outputs} salidas"),
          tag.rect(x: center - bar - 1, y: y.(inputs), width: bar, height: [ base - y.(inputs), 0 ].max, rx: 3, fill: ChartsHelper::CHART_GREEN),
          tag.rect(x: center + 1, y: y.(outputs), width: bar, height: [ base - y.(outputs), 0 ].max, rx: 3, fill: ChartsHelper::CHART_ORANGE),
          ((weeks.size - 1 - i) % every == 0 ? axis_label(l(week, format: "%-d %b"), center, height) : nil)
        ].compact)
      end
    end

    tag.svg(viewBox: "0 0 #{width} #{height}", class: "h-auto w-full", role: "img", "aria-label": "Entradas y salidas de inventario por semana") do
      safe_join(chart_grid(max, y, left, width - right) { |value| number_with_delimiter(value.round, delimiter: ",") } + bars)
    end
  end

  def category_color(name)
    return DONUT_COLORS.last if name == "Otras"

    @category_order ||= Category.order(:id).pluck(:name)
    index = @category_order.index(name)
    index ? DONUT_COLORS[index % (DONUT_COLORS.size - 1)] : DONUT_COLORS.last
  end
  
  def donut_chart(rows)
    total = rows.sum { |_, value| value.to_f }
    radius, stroke = 52, 18
    circumference = 2 * Math::PI * radius
    offset = 0.0

    slices = rows.each_with_index.map do |(label, value), i|
      length = total.positive? ? circumference * value.to_f / total : 0
      gap = rows.size > 1 && length > 3 ? 1.5 : 0
      slice = tag.circle(cx: 64, cy: 64, r: radius, fill: "none", stroke: category_color(label), "stroke-width": stroke,
                         "stroke-dasharray": "#{(length - gap).round(2)} #{circumference.round(2)}", "stroke-dashoffset": (-offset).round(2),
                         transform: "rotate(-90 64 64)") { tag.title("#{label}: #{money(value)}") }
      offset += length
      slice
    end

    tag.svg(viewBox: "0 0 128 128", class: "size-36 shrink-0", role: "img", "aria-label": "Ventas por categoría") do
      safe_join([
        tag.circle(cx: 64, cy: 64, r: radius, fill: "none", stroke: "#F3F4F6", "stroke-width": stroke),
        *slices,
        tag.text(chart_money(total), x: 64, y: 66, "text-anchor": "middle", class: "fill-gray-900 text-[17px] font-semibold"),
        tag.text("total", x: 64, y: 82, "text-anchor": "middle", class: "fill-gray-500 text-[10px]")
      ])
    end
  end

  # Junta el mapa de calor por hora en bloques de 2 horas: { [día, inicio del bloque] => [ventas, total] }
  def heat_blocks(heat)
    WEEKDAYS.each_index.to_a.product(HOUR_BLOCKS).to_h do |index, start|
      day = index + 1
      cells = [ heat.fetch([ day, start ], [ 0, 0 ]), heat.fetch([ day, start + 1 ], [ 0, 0 ]) ]
      [ [ day, start ], [ cells.sum(&:first), cells.sum(&:last) ] ]
    end
  end

  def heat_color(count, max)
    return HEAT_COLORS.first if count.zero? || max.zero?

    HEAT_COLORS[[ (count.to_f / max * (HEAT_COLORS.size - 1)).ceil, HEAT_COLORS.size - 1 ].min]
  end

  def report_params(report)
    report.preset == "personalizado" ? { desde: report.from, hasta: report.to } : { rango: report.preset }
  end

  private

  def chart_grid(max, y, x1, x2)
    (0..4).map do |n|
      value = max * n / 4
      safe_join([
        tag.line(x1: x1, x2: x2, y1: y.(value), y2: y.(value), stroke: "#E5E7EB"),
        tag.text(yield(value), x: x1 - 6, y: y.(value) + 4, "text-anchor": "end", class: "fill-gray-500 text-[11px]")
      ])
    end
  end

  def axis_label(text, x, height)
    tag.text(text, x: x, y: height - 8, "text-anchor": "middle", class: "fill-gray-500 text-[11px]")
  end
end
