module CustomersHelper
  SEGMENT_STYLES = {
    "regular"   => ["Regular", "bg-gray-100 text-gray-700"],
    "frecuente" => ["Frecuente", "bg-blue-50 text-blue-700"],
    "mayorista" => ["Mayorista", "bg-emerald-50 text-emerald-700"]
  }.freeze

  def segment_badge(customer)
    label, classes = SEGMENT_STYLES[customer.segment]
    tag.span(label, class: "rounded-full px-2.5 py-0.5 text-xs font-medium #{classes}")
  end

  def segment_options
    SEGMENT_STYLES.map { |key, (label, _)| [label, key] }
  end

  def customer_avatar(customer, size: "size-9")
    tag.span(customer.initials, class: "#{size} grid shrink-0 place-items-center rounded-xl bg-pink-50 text-sm font-semibold text-pink-700")
  end
end