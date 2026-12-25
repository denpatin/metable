import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

export default class extends Controller {
  go(event) {
    const { url } = event.currentTarget.dataset
    if (url) {
      Turbo.visit(url)
    }
  }
}
