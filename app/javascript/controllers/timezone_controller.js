import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    const zone = Intl.DateTimeFormat().resolvedOptions().timeZone
    if (this.element.dataset.chosen === "true") {
      return
    }
    if ([...this.element.options].some((option) => option.value === zone)) {
      this.element.value = zone
    }
  }
}
