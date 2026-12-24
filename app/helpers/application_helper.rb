module ApplicationHelper
  def naira(amount)
    number_to_currency(amount, unit: "₦", precision: 0)
  end

  def status_badge(text, color)
    classes = {
      green: "bg-green-100 text-green-800",
      red: "bg-red-100 text-red-800",
      amber: "bg-amber-100 text-amber-800",
      gray: "bg-gray-100 text-gray-700",
      blue: "bg-blue-100 text-blue-800"
    }
    tag.span(text, class: "inline-block rounded-full px-2.5 py-0.5 text-xs font-medium #{classes[color]}")
  end
end
