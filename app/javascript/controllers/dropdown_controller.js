import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "menu"]

  toggle() {
    this.setOpen(this.menuTarget.hidden)
  }

  close() {
    this.setOpen(false)
  }

  closeOutside(event) {
    if (!this.element.contains(event.target)) this.close()
  }

  setOpen(open) {
    this.menuTarget.hidden = !open
    this.buttonTarget.setAttribute("aria-expanded", open)
  }
}
