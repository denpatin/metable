import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "panel"]

  connect() {
    this.update()
  }

  update() {
    const { value } = this.sourceTarget
    for (const panel of this.panelTargets) {
      panel.hidden = !panel.dataset.revealWhen.split(" ").includes(value)
    }
  }
}
