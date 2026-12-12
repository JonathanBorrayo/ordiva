class SalesStats
  PERIODS = {
    "7d"  => { label: "7 días",   length: 7,  unit: :day },
    "30d" => { label: "30 días",  length: 30, unit: :day },
    "12m" => { label: "12 meses", length: 12, unit: :month }
  }.freeze

  attr_reader :period

  def initialize(period = nil, today: Date.current)
    @period = PERIODS.key?(period) ? period : "30d"
    @today = today
  end

  def self.month_total(date = Date.current)
    Sale.effective.where(created_at: date.all_month).sum(:total)
  end

  def unit = PERIODS[period][:unit]
  def length = PERIODS[period][:length]

  # Fechas de cada punto: días o primeros de mes, de la más vieja a la más nueva
  def current_buckets
    last = unit == :day ? @today : @today.beginning_of_month
    (0...length).map { |i| shift(last, i - (length - 1)) }
  end

  def previous_buckets
    current_buckets.map { |date| shift(date, -length) }
  end

  def current_series = @current_series ||= series(current_buckets)
  def previous_series = @previous_series ||= series(previous_buckets)

  def current_total = current_series.sum { |_, total| total }
  def previous_total = previous_series.sum { |_, total| total }

  def change_percent
    return nil if previous_total.zero?

    ((current_total - previous_total) / previous_total * 100).round(1)
  end

  private

  def shift(date, steps)
    unit == :day ? date + steps : date.advance(months: steps)
  end

  def series(buckets)
    last_moment = unit == :day ? buckets.last.end_of_day : buckets.last.end_of_month.end_of_day
    totals = Hash.new(BigDecimal("0"))

    Sale.effective.where(created_at: buckets.first.beginning_of_day..last_moment)
        .pluck(:created_at, :total).each do |time, total|
      day = time.in_time_zone.to_date
      totals[unit == :day ? day : day.beginning_of_month] += total
    end

    buckets.map { |date| [ date, totals[date] ] }
  end
end
