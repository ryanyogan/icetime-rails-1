class DashboardController < ApplicationController
  def index
    load_dashboard_data
    
    # Enable Turbo Stream updates for dashboard
    respond_to do |format|
      format.html
      format.turbo_stream { render turbo_stream: turbo_stream.replace("dashboard", template: "dashboard/index") }
    end
  end

  def update_calendar
    @current_date = params[:current_date] ? Date.parse(params[:current_date]) : Date.current
    @view_mode = params[:view_mode] || 'week'
    load_dashboard_data
    
    respond_to do |format|
      format.turbo_stream { 
        render turbo_stream: [
          turbo_stream.replace("calendar_view", partial: "dashboard/calendar_view", 
                            locals: { 
                              calendar_events: @calendar_events, 
                              user_role: Current.user.role,
                              current_date: @current_date,
                              view_mode: @view_mode
                            }),
          turbo_stream.replace("dashboard", template: "dashboard/index")
        ]
      }
    end
  end

  private

  def load_dashboard_data
    if Current.user.trainer?
      # Trainer dashboard data
      @upcoming_slots = Current.user.slots.upcoming.limit(5)
      @total_slots = Current.user.slots.count
      @total_bookings = Booking.joins(:slot).where(slots: { trainer_id: Current.user.id }).approved.count
      @pending_requests = Booking.joins(:slot).where(slots: { trainer_id: Current.user.id }).pending.count
      @recent_messages = Message.joins(:slot).where(slots: { trainer_id: Current.user.id }).includes(:user, :slot).order(created_at: :desc).limit(5)
      @pending_slots = Current.user.slots.where(start_time: Time.current.beginning_of_day..Time.current.end_of_day)
      
      # Hockey-focused dashboard data
      @today_sessions = Current.user.slots.where(start_time: Time.current.beginning_of_day..Time.current.end_of_day).includes(:bookings)
      @this_week_sessions = Current.user.slots.where(start_time: Time.current.beginning_of_week..Time.current.end_of_week).includes(:bookings)
      @this_month_sessions = Current.user.slots.where(start_time: Time.current.beginning_of_month..Time.current.end_of_month).includes(:bookings)
      
      # Calendar events for trainer (slots + pending requests)
      slot_events = Current.user.slots.upcoming.includes(:bookings).map do |slot|
        {
          id: slot.id,
          location: slot.location,
          start_time: slot.start_time.iso8601,
          end_time: slot.end_time.iso8601,
          travel_time: slot.travel_time,
          available_spots: slot.available_spots,
          capacity: slot.capacity,
          description: slot.description,
          status: slot.status,
          bookings_count: slot.bookings.approved.count,
          pending_count: slot.bookings.pending.count,
          event_type: 'slot'
        }
      end
      
      # Add pending requests as separate events
      pending_events = Current.user.slots.joins(:bookings).where(bookings: { status: 'pending' }).includes(:bookings).map do |slot|
        slot.bookings.pending.map do |booking|
          {
            id: "pending_#{booking.id}",
            location: slot.location,
            start_time: slot.start_time.iso8601,
            end_time: slot.end_time.iso8601,
            travel_time: slot.travel_time,
            skater_name: booking.user.name,
            booking_id: booking.id,
            slot_id: slot.id,
            event_type: 'pending_request'
          }
        end
      end.flatten
      
      @calendar_events = slot_events + pending_events
    else
      # Skater dashboard data
      @upcoming_bookings = Current.user.bookings.approved.joins(:slot).where(slots: { start_time: Time.current.. }).includes(:slot).order('slots.start_time ASC').limit(5)
      @total_bookings = Current.user.bookings.approved.count
      @pending_requests = Current.user.bookings.pending.count
      @favorite_trainers = User.joins(slots: :bookings).where(bookings: { user: Current.user, status: 'approved' }).group('users.id').order('COUNT(bookings.id) DESC').limit(3)
      @recent_messages = Message.joins(:slot, :user).where(slots: { id: Current.user.booked_slots.pluck(:id) }).includes(:user, :slot).order(created_at: :desc).limit(5)
      @available_slots = Slot.open.upcoming.where.not(id: Current.user.booked_slots.pluck(:id)).limit(5)
      
      # Hockey-focused dashboard data
      @today_sessions = Current.user.bookings.joins(:slot).where(slots: { start_time: Time.current.beginning_of_day..Time.current.end_of_day }).includes(:slot)
      @this_week_sessions = Current.user.bookings.joins(:slot).where(slots: { start_time: Time.current.beginning_of_week..Time.current.end_of_week }).includes(:slot)
      @this_month_sessions = Current.user.bookings.joins(:slot).where(slots: { start_time: Time.current.beginning_of_month..Time.current.end_of_month }).includes(:slot)
      
      # Calendar events for skater (both booked and available)
      booked_slots = Current.user.bookings.approved.joins(:slot).includes(:slot).map do |booking|
        slot = booking.slot
        {
          id: slot.id,
          location: slot.location,
          start_time: slot.start_time.iso8601,
          end_time: slot.end_time.iso8601,
          travel_time: slot.travel_time,
          available_spots: slot.available_spots,
          capacity: slot.capacity,
          description: slot.description,
          status: slot.status,
          booking_status: booking.status,
          trainer_name: slot.trainer.name
        }
      end
      
      pending_slots = Current.user.bookings.pending.joins(:slot).includes(:slot).map do |booking|
        slot = booking.slot
        {
          id: slot.id,
          location: slot.location,
          start_time: slot.start_time.iso8601,
          end_time: slot.end_time.iso8601,
          travel_time: slot.travel_time,
          available_spots: slot.available_spots,
          capacity: slot.capacity,
          description: slot.description,
          status: slot.status,
          booking_status: booking.status,
          trainer_name: slot.trainer.name
        }
      end
      
      @calendar_events = booked_slots + pending_slots
    end
  end
end
