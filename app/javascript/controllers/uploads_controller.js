import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["list", "input", "zone", "error"]
  static values = { url: String, field: Number, limit: Number, tooBig: String }

  pick(event) {
    this.upload(event.target.files)
    event.target.value = ""
  }

  over(event) {
    event.preventDefault()
    this.zoneTarget.classList.add("is-over")
  }

  leave() {
    this.zoneTarget.classList.remove("is-over")
  }

  drop(event) {
    event.preventDefault()
    this.leave()
    this.upload(event.dataTransfer.files)
  }

  remove(event) {
    event.currentTarget.closest("li").remove()
  }

  upload(files) {
    this.errorTarget.hidden = true
    Array.from(files).forEach((file) => this.send(file))
  }

  async send(file) {
    if (file.size > this.limitValue) return this.fail(`${file.name}: ${this.tooBigValue}`)
    const chip = document.createElement("li")
    chip.className = "file-chip is-pending"
    chip.textContent = file.name
    this.listTarget.append(chip)
    const body = new FormData()
    body.append("file", file)
    body.append("field_id", this.fieldValue)
    try {
      const response = await fetch(this.urlValue, { method: "POST", body, headers: this.headers() })
      const text = await response.text()
      if (response.ok) {
        chip.outerHTML = text
      } else {
        chip.remove()
        this.fail(`${file.name}: ${text}`)
      }
    } catch {
      chip.remove()
      this.fail(file.name)
    }
  }

  fail(message) {
    this.errorTarget.textContent = message
    this.errorTarget.hidden = false
  }

  headers() {
    const token = document.querySelector("meta[name=csrf-token]")?.content
    return { "X-CSRF-Token": token, Accept: "text/html" }
  }
}
