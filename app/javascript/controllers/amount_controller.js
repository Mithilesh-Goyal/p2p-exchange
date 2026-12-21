import { Controller } from "@hotwired/stimulus"

// Quick-pick amounts: tapping a chip fills the amount field and highlights the chip.
export default class extends Controller {
  static targets = ["input", "chip"]

  connect() {
    this.highlight()
  }

  pick(event) {
    this.inputTarget.value = event.params.amount
    this.inputTarget.dispatchEvent(new Event("input", { bubbles: true }))
    this.highlight()
  }

  highlight() {
    const current = this.inputTarget.value
    this.chipTargets.forEach((chip) => {
      chip.classList.toggle("selected", chip.dataset.amountAmountParam === current)
    })
  }
}
