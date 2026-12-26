import { Controller } from "@hotwired/stimulus"

// The previews on /components can be tried out (menus, tabs, dialogs), but
// their links and forms lead nowhere in this application, so they stay put.
export default class extends Controller {
  stay(event) {
    if (event.type === "submit" || event.target.closest("a")) event.preventDefault()
  }
}
