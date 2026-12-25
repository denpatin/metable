import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"
import { csrfHeaders } from "csrf"
import { GridStack } from "gridstack"

const JSON_HEADERS = { "content-type": "application/json", accept: "text/html, application/json" }

export default class extends Controller {
  static targets = ["board"]
  static values = { url: String, builderUrl: String, createUrl: String, columns: Number, rowHeight: Number }

  connect() {
    this.grid = GridStack.init(
      {
        column: this.columnsValue,
        cellHeight: this.rowHeightValue,
        margin: 6,
        float: true,
        animate: false,
        minRow: 20,
        acceptWidgets: ".palette-item",
        resizable: { handles: "all" },
      },
      this.boardTarget,
    )
    GridStack.setupDragIn(".palette-item:not([data-disabled])", { appendTo: "body", helper: "clone" })
    this.grid.on("dragstart resizestart", () => {
      this.interacting = true
    })
    this.grid.on("change", () => this.persist())
    this.grid.on("dropped", (_event, _previous, node) => this.dropped(node))
    this.grid.on("dragstop resizestop", () => {
      setTimeout(() => {
        this.interacting = false
      }, 0)
    })
    this.onClick = (event) => this.select(event)
    this.boardTarget.addEventListener("click", this.onClick)
  }

  disconnect() {
    this.boardTarget.removeEventListener("click", this.onClick)
    this.grid?.destroy(false)
  }

  add(event) {
    const item = event.currentTarget
    if (item.dataset.disabled !== undefined) {
      return
    }
    this.create({ kind: item.dataset.kind })
  }

  dropped(node) {
    const { kind } = node.el.dataset
    setTimeout(() => this.grid.removeWidget(node.el, true, false), 0)
    this.create({ kind, x: node.x, y: node.y, w: node.w, h: node.h })
  }

  select(event) {
    if (this.interacting) {
      return
    }
    const item = event.target.closest(".grid-stack-item")
    if (!item) {
      return
    }
    Turbo.visit(`${this.builderUrlValue}?widget=${item.getAttribute("gs-id")}`)
  }

  create(body) {
    fetch(this.createUrlValue, {
      method: "POST",
      headers: csrfHeaders(JSON_HEADERS),
      body: JSON.stringify(body),
    }).then((response) => Turbo.visit(response.url || this.builderUrlValue))
  }

  persist() {
    const widgets = this.grid.save(false).map((node) => ({ id: node.id, x: node.x, y: node.y, w: node.w, h: node.h }))
    fetch(this.urlValue, { method: "PATCH", headers: csrfHeaders(JSON_HEADERS), body: JSON.stringify({ widgets }) })
      .then((response) => {
        if (!response.ok) {
          this.reload()
        }
      })
      .catch(() => this.reload())
  }

  reload() {
    Turbo.visit(this.builderUrlValue)
  }
}
