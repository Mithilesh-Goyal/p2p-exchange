import { Controller } from "@hotwired/stimulus"

// Aligns each message to the side of its sender, keeps the log scrolled to the newest
// message, and clears the input after sending. Messages arrive through Turbo Streams.
export default class extends Controller {
  static targets = ["log", "input"]
  static values = { userId: Number }

  connect() {
    this.decorate()
    this.observer = new MutationObserver(() => this.decorate())
    this.observer.observe(this.logTarget, { childList: true })
  }

  disconnect() {
    this.observer?.disconnect()
  }

  decorate() {
    this.logTarget.querySelectorAll(".msg").forEach((el) => {
      el.classList.toggle("mine", Number(el.dataset.senderId) === this.userIdValue)
    })
    this.logTarget.scrollTop = this.logTarget.scrollHeight
  }

  reset(event) {
    if (event.detail.success && this.hasInputTarget) {
      this.inputTarget.value = ""
      this.inputTarget.focus()
    }
  }
}
