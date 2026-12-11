import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "button"]

  connect() { this.set(localStorage.getItem("sidebar-collapsed") === "true") }
  toggle() { this.set(this.panelTarget.dataset.collapsed !== "true") }

  set(collapsed) {
    this.panelTarget.dataset.collapsed = collapsed
    this.buttonTarget.setAttribute("aria-expanded", !collapsed)
    localStorage.setItem("sidebar-collapsed", collapsed)
  }
}