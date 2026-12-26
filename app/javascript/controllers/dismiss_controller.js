import { Controller } from "@hotwired/stimulus"

// Removes its element from the page, e.g. a message that the user closed.
export default class extends Controller {
  remove() {
    this.element.remove()
  }
}
