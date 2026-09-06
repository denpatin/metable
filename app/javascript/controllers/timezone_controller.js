import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    const zone = Intl.DateTimeFormat().resolvedOptions().timeZone
    if (!zone || this.element.dataset.chosen === "true") return
    const option = Array.from(this.element.options).find((o) => o.value === zone)
    if (option) this.element.value = zone
  }
}
