import { Controller } from "@hotwired/stimulus"

const money = new Intl.NumberFormat("es-MX", { style: "currency", currency: "MXN" })

export default class extends Controller {
  static targets = ["items", "template", "row", "lineTotal", "total"]

  connect() { this.recalculate() }

  add(event) {
    event.preventDefault()
    const html = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, Date.now().toString())
    this.itemsTarget.insertAdjacentHTML("beforeend", html)
    this.recalculate()
  }

  remove(event) {
    event.preventDefault()
    if (this.rowTargets.length > 1) event.target.closest("[data-sale-form-target='row']").remove()
    this.recalculate()
  }

  recalculate() {
    let total = 0
    this.rowTargets.forEach((row) => {
      const option = row.querySelector("select").selectedOptions[0]
      const price = parseFloat(option?.dataset.price || 0)
      const quantity = parseInt(row.querySelector("input[type=number]").value || 0)
      const line = price * quantity
      row.querySelector("[data-sale-form-target='lineTotal']").textContent = money.format(line)
      total += line
    })
    this.totalTarget.textContent = money.format(total)
  }
}