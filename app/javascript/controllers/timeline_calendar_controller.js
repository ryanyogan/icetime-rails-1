import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["timeline", "weekRange", "weekButton", "monthButton"]
  static values = {
    currentDate: String,
    events: Array,
    userRole: String
  }

  connect() {
    this.currentDate = new Date(this.currentDateValue)
    this.viewMode = 'week'
    this.setupTurboStreams()
  }

  setupTurboStreams() {
    // Listen for real-time updates
    document.addEventListener('turbo:before-stream-render', (event) => {
      if (event.detail.newStream && event.detail.newStream.target === 'calendar_view') {
        this.refreshTimelineData()
      }
    })
  }

  refreshTimelineData() {
    // Fetch latest timeline data from server
    fetch('/dashboard/update_calendar', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
      }
    })
    .then(response => response.text())
    .then(html => {
      // Timeline will be updated via Turbo Stream
    })
    .catch(error => console.error('Error refreshing timeline:', error))
  }

  showWeek() {
    this.animateViewChange(() => {
      this.viewMode = 'week'
      this.updateButtonStates()
      this.updateTimeline()
    })
  }

  showMonth() {
    this.animateViewChange(() => {
      this.viewMode = 'month'
      this.updateButtonStates()
      this.updateTimeline()
    })
  }

  goToToday() {
    this.animateViewChange(() => {
      this.currentDate = new Date()
      this.updateTimeline()
    })
  }

  nextWeek() {
    this.animateViewChange(() => {
      this.currentDate.setDate(this.currentDate.getDate() + 7)
      this.updateTimeline()
    })
  }

  previousWeek() {
    this.animateViewChange(() => {
      this.currentDate.setDate(this.currentDate.getDate() - 7)
      this.updateTimeline()
    })
  }

  nextMonth() {
    this.animateViewChange(() => {
      this.currentDate.setMonth(this.currentDate.getMonth() + 1)
      this.updateTimeline()
    })
  }

  previousMonth() {
    this.animateViewChange(() => {
      this.currentDate.setMonth(this.currentDate.getMonth() - 1)
      this.updateTimeline()
    })
  }

  updateButtonStates() {
    if (this.hasWeekButtonTarget && this.hasMonthButtonTarget) {
      if (this.viewMode === 'week') {
        this.weekButtonTarget.classList.add('bg-[var(--text-primary)]', 'text-white')
        this.monthButtonTarget.classList.remove('bg-[var(--text-primary)]', 'text-white')
      } else {
        this.monthButtonTarget.classList.add('bg-[var(--text-primary)]', 'text-white')
        this.weekButtonTarget.classList.remove('bg-[var(--text-primary)]', 'text-white')
      }
    }
  }

  updateTimeline() {
    // Update the timeline via Turbo Frame
    const form = document.createElement('form')
    form.method = 'POST'
    form.action = '/dashboard/update_calendar'
    form.style.display = 'none'
    
    // Add CSRF token
    const csrfToken = document.querySelector('meta[name="csrf-token"]').content
    const csrfInput = document.createElement('input')
    csrfInput.type = 'hidden'
    csrfInput.name = 'authenticity_token'
    csrfInput.value = csrfToken
    form.appendChild(csrfInput)
    
    // Add view mode
    const viewInput = document.createElement('input')
    viewInput.type = 'hidden'
    viewInput.name = 'view_mode'
    viewInput.value = this.viewMode
    form.appendChild(viewInput)
    
    // Add current date
    const dateInput = document.createElement('input')
    dateInput.type = 'hidden'
    dateInput.name = 'current_date'
    dateInput.value = this.currentDate.toISOString()
    form.appendChild(dateInput)
    
    document.body.appendChild(form)
    form.submit()
    document.body.removeChild(form)
  }

  animateViewChange(callback) {
    if (this.hasTimelineTarget) {
      this.timelineTarget.style.transition = 'opacity 0.3s ease-out'
      this.timelineTarget.style.opacity = '0'
      
      setTimeout(() => {
        callback()
        this.timelineTarget.style.opacity = '1'
        
        setTimeout(() => {
          this.timelineTarget.style.transition = ''
        }, 300)
      }, 300)
    } else {
      callback()
    }
  }

  // Handle booking actions from timeline events
  approveRequest(bookingId) {
    this.handleBookingAction(bookingId, 'approve')
  }

  rejectRequest(bookingId) {
    this.handleBookingAction(bookingId, 'reject')
  }

  handleBookingAction(bookingId, action) {
    const booking = this.eventsValue.find(event => event.booking_id === bookingId)
    if (!booking) return

    fetch(`/slots/${booking.slot_id}/bookings/${bookingId}/${action}`, {
      method: 'PATCH',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
      }
    })
    .then(response => {
      if (response.ok) {
        this.refreshTimelineData()
      }
    })
    .catch(error => console.error('Error handling booking action:', error))
  }
}