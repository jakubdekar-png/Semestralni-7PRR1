import { Controller } from "@hotwired/stimulus"

// Shows the panel at the same position as the clicked tab. The look of the
// selected tab comes from its aria-selected attribute (aria-selected: classes).
export default class extends Controller {
  static targets = [ "tab", "panel" ]

  connect() {
    this.show(0)
  }

  select(event) {
    this.show(this.tabTargets.indexOf(event.currentTarget))
  }

  show(index) {
    this.tabTargets.forEach((tab, i) => tab.setAttribute("aria-selected", i === index))
    this.panelTargets.forEach((panel, i) => panel.hidden = i !== index)
  }
}
