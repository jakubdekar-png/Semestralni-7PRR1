import { Controller } from "@hotwired/stimulus"

// Opens and closes a native <dialog>. Escape closes it as well, the browser
// takes care of that.
export default class extends Controller {
  static targets = [ "dialog" ]

  open() {
    this.dialogTarget.showModal()
  }

  close() {
    this.dialogTarget.close()
  }
}
