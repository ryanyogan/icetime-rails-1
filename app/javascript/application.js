// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// Configure Turbo for optimal performance
import { Turbo } from "@hotwired/turbo-rails"

// Enable Turbo for smooth page transitions
Turbo.session.drive = true

// Enable advanced caching
Turbo.session.cache = {
  enabled: true,
  maxSize: 100
}

// Add performance monitoring
document.addEventListener('turbo:load', () => {
  // Track page load performance
  if (window.performance && window.performance.mark) {
    window.performance.mark('turbo:load')
  }
})

document.addEventListener('turbo:before-cache', () => {
  // Clean up before caching
  document.querySelectorAll('[data-turbo-temporary]').forEach(el => el.remove())
})

document.addEventListener('turbo:submit-start', (event) => {
  // Only add loading states for form submissions
  document.body.classList.add('turbo-loading')
})

document.addEventListener('turbo:submit-end', (event) => {
  // Remove loading states after form submission
  document.body.classList.remove('turbo-loading')
})

document.addEventListener('turbo:load', (event) => {
  // Reinitialize any components that need it
  if (window.Stimulus) {
    window.Stimulus.load()
  }
})
