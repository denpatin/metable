import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "panel"]

  connect() {
    this.update()
  }

  update() {
    const value = this.sourceTarget.value
    this.panelTargets.forEach((panel) => {
      panel.hidden = !panel.dataset.revealWhen.split(" ").includes(value)
    })
  }
}
