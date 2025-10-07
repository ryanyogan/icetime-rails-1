import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="chat-scroll"
export default class extends Controller {
  connect() {
    this.scrollToBottom()
    
    // Listen for turbo stream updates
    this.element.addEventListener('turbo:before-stream-render', () => {
      this.shouldScroll = this.isScrolledToBottom()
    })
    
    this.element.addEventListener('turbo:after-stream-render', () => {
      if (this.shouldScroll) {
        this.scrollToBottom()
      }
    })
  }

  scrollToBottom() {
    requestAnimationFrame(() => {
      this.element.scrollTop = this.element.scrollHeight
    })
  }

  isScrolledToBottom() {
    const threshold = 50 // pixels from bottom
    return this.element.scrollHeight - this.element.scrollTop - this.element.clientHeight < threshold
  }

  // Called when new messages are added via Turbo Streams
  messageAdded() {
    this.scrollToBottom()
  }
}
