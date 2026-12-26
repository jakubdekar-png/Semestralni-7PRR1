import { Controller } from "@hotwired/stimulus"

// Copies the source code of a component example (/components) to the clipboard.
export default class extends Controller {
  static targets = [ "source", "button" ]
  static values = { copied: String }

  async copy() {
    await navigator.clipboard.writeText(this.sourceTarget.textContent)

    const label = this.buttonTarget.textContent
    this.buttonTarget.textContent = this.copiedValue
    setTimeout(() => { this.buttonTarget.textContent = label }, 1500)
  }
}
