import { Controller } from "@hotwired/stimulus"

// Keep the href as a no-JS fallback. A plain click opens the Flatpack modal
// through data-modal-id; this only stops the browser from also navigating.
export default class extends Controller {
  open(event) {
    if (event.defaultPrevented) return
    if (event.button !== 0) return
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return

    event.preventDefault()
  }
}
