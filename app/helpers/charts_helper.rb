module ChartsHelper
  CHART_BLUE = "#257DE0".freeze
  CHART_ORANGE = "#F47230".freeze
  CHART_GREEN = "#00B894".freeze

  # Gráfica 1: línea del periodo actual (con área) contra el periodo anterior (punteada)
  def trend_chart(current:, previous:, unit:, width: 640, height: 220)
    left, right, top, bottom = (width < 500 ? 48 : 64), 24, 12, 28
    max = nice_max((current + previous).map { |_, total| total.to_f }.max)
    count = current.size
    step_x = (width - left - right).to_f / [ count - 1, 1 ].max

    x = ->(i) { (left + i * step_x).round(1) }
    y = ->(value) { (top + (height - top - bottom) * (1 - value.to_f / max)).round(1) }
    points = ->(series) { series.each_with_index.map { |(_, total), i| "#{x.(i)},#{y.(total)}" }.join(" ") }
    base = height - bottom

    grid = (0..4).map do |n|
      value = max * n / 4
      safe_join([
        tag.line(x1: left, x2: width - right, y1: y.(value), y2: y.(value), stroke: "#E5E7EB"),
        tag.text(chart_money(value), x: left - 8, y: y.(value) + 4, "text-anchor": "end", class: "fill-gray-500 text-[11px]")
      ])
    end

    every = (count / (width < 500 ? 4.0 : 6.0)).ceil
    labels = current.each_with_index.filter_map do |(date, _), i|
      next unless (count - 1 - i) % every == 0

      tag.text(chart_date(date, unit), x: x.(i), y: height - 8, "text-anchor": "middle", class: "fill-gray-500 text-[11px]")
    end

    hovers = current.each_with_index.map do |(date, total), i|
      tag.g(class: "group") do
        safe_join([
          tag.title("#{chart_date(date, unit)}: #{money(total)} (antes #{money(previous[i].last)})"),
          tag.rect(x: x.(i) - step_x / 2, y: top, width: step_x, height: base - top, fill: "transparent"),
          tag.circle(cx: x.(i), cy: y.(total), r: 4, fill: CHART_BLUE, stroke: "white", "stroke-width": 2,
                     class: "opacity-0 group-hover:opacity-100")
        ])
      end
    end

    tag.svg(viewBox: "0 0 #{width} #{height}", class: "h-auto w-full", role: "img",
            "aria-label": "Ventas del periodo actual comparadas con el periodo anterior") do
      safe_join([
        *grid,
        tag.polygon(points: "#{x.(0)},#{base} #{points.(current)} #{x.(count - 1)},#{base}", fill: CHART_BLUE, "fill-opacity": 0.1),
        tag.polyline(points: points.(previous), fill: "none", stroke: CHART_ORANGE, "stroke-width": 2, "stroke-dasharray": "5 4"),
        tag.polyline(points: points.(current), fill: "none", stroke: CHART_BLUE, "stroke-width": 2, "stroke-linejoin": "round"),
        *labels,
        *hovers
      ])
    end
  end

  # Gráfica 4: anillo de progreso de la meta mensual
  def goal_ring(sold:, goal:)
    ratio = goal.to_f.positive? ? sold.to_f / goal.to_f : 0
    radius = 52
    circumference = 2 * Math::PI * radius
    filled = (circumference * [ ratio, 1 ].min).round(2)
    color = ratio >= 1 ? CHART_GREEN : CHART_BLUE

    tag.svg(viewBox: "0 0 128 128", class: "size-40", role: "img", "aria-label": "#{(ratio * 100).round}% de la meta mensual") do
      safe_join([
        tag.circle(cx: 64, cy: 64, r: radius, fill: "none", stroke: "#E5E7EB", "stroke-width": 12),
        (tag.circle(cx: 64, cy: 64, r: radius, fill: "none", stroke: color, "stroke-width": 12, "stroke-linecap": "round",
                    "stroke-dasharray": "#{filled} #{circumference.round(2)}", transform: "rotate(-90 64 64)") if filled.positive?),
        tag.text("#{(ratio * 100).round}%", x: 64, y: 72, "text-anchor": "middle", class: "fill-gray-900 text-[24px] font-semibold")
      ].compact)
    end
  end

  # compact: true muestra solo "▲ 4.1%", para tarjetas angostas
  def change_badge(percent, compact: false)
    return tag.span(compact ? "—" : "Sin datos del periodo anterior", class: "text-xs text-gray-500") if percent.nil?

    up = percent >= 0
    tag.span("#{up ? "▲" : "▼"} #{percent.abs}%#{" vs periodo anterior" unless compact}",
             class: "rounded-full px-2 py-0.5 text-xs font-medium #{up ? "bg-emerald-50 text-emerald-700" : "bg-red-50 text-red-700"}")
  end

  def chart_date(date, unit)
    unit == :day ? l(date, format: "%-d %b") : l(date, format: "%b %Y")
  end

  private

  def nice_max(value)
    return 100 if value.nil? || value.zero?

    magnitude = 10**Math.log10(value).floor
    (value / magnitude).ceil * magnitude
  end

  def chart_money(value)
    value >= 1000 ? "$#{number_with_precision(value / 1000.0, precision: 1, separator: ".", strip_insignificant_zeros: true)}k" : "$#{value.round}"
  end
end
