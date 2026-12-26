import { Controller } from "@hotwired/stimulus"

// Opens and closes a menu. A click outside the menu or Escape closes it.
export default class extends Controller {
  static targets = [ "menu" ]

  toggle() {
    this.menuTarget.hidden = !this.menuTarget.hidden
  }

  hide(event) {
    if (event.type === "click" && this.element.contains(event.target)) return

    this.menuTarget.hidden = true
  }
}
