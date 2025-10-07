import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu"]

  connect() {
    // Close menu when clicking outside
    document.addEventListener('click', this.handleClickOutside.bind(this))
  }

  disconnect() {
    document.removeEventListener('click', this.handleClickOutside.bind(this))
  }

  toggle() {
    const menu = document.getElementById('mobile-menu')
    if (menu) {
      menu.classList.toggle('hidden')
    } else {
      console.warn('Mobile menu element not found')
    }
  }

  close() {
    const menu = document.getElementById('mobile-menu')
    if (menu) {
      menu.classList.add('hidden')
    }
  }

  handleClickOutside(event) {
    const menu = document.getElementById('mobile-menu')
    const button = document.getElementById('mobile-menu-button')
    
    if (menu && button && !menu.contains(event.target) && !button.contains(event.target)) {
      this.close()
    }
  }
}
