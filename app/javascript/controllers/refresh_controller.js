import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String, interval: Number }

  connect() {
    if (this.intervalValue > 0) {
      this.timer = setInterval(() => this.tick(), this.intervalValue * 1000)
    }
  }

  disconnect() {
    clearInterval(this.timer)
  }

  tick() {
    if (this.element.src) {
      this.element.reload()
    } else {
      this.element.src = this.urlValue
    }
  }
}
