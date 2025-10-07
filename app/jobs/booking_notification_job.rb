class BookingNotificationJob < ApplicationJob
  queue_as :default

  def perform(booking, action)
    case action
    when "request_created"
      notify_trainer_of_request(booking)
    when "request_approved"
      notify_skater_of_approval(booking)
    when "request_rejected"
      notify_skater_of_rejection(booking)
    when "booking_cancelled"
      notify_cancellation(booking)
    when "slot_cancelled"
      notify_slot_cancellation(booking)
    end
  end

  private

  def notify_trainer_of_request(booking)
    # Create notification for trainer
    Notification.create!(
      user: booking.slot.trainer,
      slot: booking.slot,
      booking: booking,
      notification_type: "booking_request",
      title: "New Booking Request",
      message: "#{booking.user.name} has requested to join your session at #{booking.slot.location} on #{booking.slot.formatted_date}",
      read: false
    )
    
    # Broadcast real-time update
    broadcast_to_trainer(booking, "new_request")
  end

  def notify_skater_of_approval(booking)
    # Create notification for skater
    Notification.create!(
      user: booking.user,
      slot: booking.slot,
      booking: booking,
      notification_type: "booking_approved",
      title: "Booking Approved!",
      message: "Your request for #{booking.slot.location} on #{booking.slot.formatted_date} has been approved. Fee: #{booking.slot.fee_display}",
      read: false
    )
    
    # Broadcast real-time update
    broadcast_to_skater(booking, "approved")
  end

  def notify_skater_of_rejection(booking)
    # Create notification for skater
    Notification.create!(
      user: booking.user,
      slot: booking.slot,
      booking: booking,
      notification_type: "booking_rejected",
      title: "Booking Rejected",
      message: "Your request for #{booking.slot.location} on #{booking.slot.formatted_date} has been rejected",
      read: false
    )
    
    # Broadcast real-time update
    broadcast_to_skater(booking, "rejected")
  end

  def notify_cancellation(booking)
    # Notify trainer when skater cancels
    Notification.create!(
      user: booking.slot.trainer,
      slot: booking.slot,
      booking: booking,
      notification_type: "booking_cancelled",
      title: "Booking Cancelled",
      message: "#{booking.user.name} has cancelled their booking for #{booking.slot.location} on #{booking.slot.formatted_date}",
      read: false
    )
    
    # Notify skater about cancellation fee
    Notification.create!(
      user: booking.user,
      slot: booking.slot,
      booking: booking,
      notification_type: "cancellation_fee",
      title: "Cancellation Fee Notice",
      message: "You will be charged the full fee of #{booking.slot.fee_display} for cancelling this session",
      read: false
    )
  end

  def notify_slot_cancellation(booking)
    # Notify all skaters when trainer cancels slot
    Notification.create!(
      user: booking.user,
      slot: booking.slot,
      booking: booking,
      notification_type: "slot_cancelled",
      title: "Session Cancelled",
      message: "The session at #{booking.slot.location} on #{booking.slot.formatted_date} has been cancelled by the trainer",
      read: false
    )
  end

  def broadcast_to_trainer(booking, type)
    Turbo::StreamsChannel.broadcast_replace_to(
      "user_#{booking.slot.trainer.id}_notifications",
      target: "notifications",
      partial: "notifications/notification_list",
      locals: { user: booking.slot.trainer }
    )
    
    # Broadcast notification count update
    broadcast_notification_count(booking.slot.trainer)
    
    # Broadcast flash message
    broadcast_flash_message(booking.slot.trainer, "New booking request from #{booking.user.name}")
    
    # Broadcast timeline update for trainer
    broadcast_timeline_update(booking.slot.trainer)
  end

  def broadcast_to_skater(booking, type)
    Turbo::StreamsChannel.broadcast_replace_to(
      "user_#{booking.user.id}_notifications",
      target: "notifications",
      partial: "notifications/notification_list",
      locals: { user: booking.user }
    )
    
    # Broadcast notification count update
    broadcast_notification_count(booking.user)
    
    # Broadcast flash message based on action
    case type
    when "request_approved"
      broadcast_flash_message(booking.user, "Your booking request has been approved!")
    when "request_rejected"
      broadcast_flash_message(booking.user, "Your booking request was declined")
    when "booking_cancelled"
      broadcast_flash_message(booking.user, "Your booking has been cancelled")
    when "slot_cancelled"
      broadcast_flash_message(booking.user, "The session has been cancelled by the trainer")
    end
    
    # Broadcast timeline update for skater
    broadcast_timeline_update(booking.user)
  end

  def broadcast_notification_count(user)
    # Broadcast updated notification count to both desktop and mobile headers
    Turbo::StreamsChannel.broadcast_replace_to(
      "user_#{user.id}_notifications",
      target: "notification_count",
      partial: "notifications/notification_count",
      locals: { user: user }
    )
    
    Turbo::StreamsChannel.broadcast_replace_to(
      "user_#{user.id}_notifications",
      target: "notification_count_mobile",
      partial: "notifications/notification_count",
      locals: { user: user }
    )
  end

  def broadcast_flash_message(user, message)
    # Broadcast flash message to user
    Turbo::StreamsChannel.broadcast_prepend_to(
      "user_#{user.id}_notifications",
      target: "flash-messages",
      partial: "shared/flash_message",
      locals: { message: message, type: "notice" }
    )
  end

  def broadcast_timeline_update(user)
    # Broadcast timeline update to user
    Turbo::StreamsChannel.broadcast_replace_to(
      "user_#{user.id}_notifications",
      target: "calendar_view",
      partial: "dashboard/calendar_view",
      locals: { 
        calendar_events: get_calendar_events_for_user(user),
        user_role: user.role
      }
    )
  end

  def get_calendar_events_for_user(user)
    if user.trainer?
      # Get trainer's slots and pending requests
      slot_events = user.slots.upcoming.includes(:bookings).map do |slot|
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
      pending_events = user.slots.joins(:bookings).where(bookings: { status: 'pending' }).includes(:bookings).map do |slot|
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
      
      slot_events + pending_events
    else
      # Get skater's bookings
      user.bookings.includes(:slot).map do |booking|
        {
          id: booking.id,
          location: booking.slot.location,
          start_time: booking.slot.start_time.iso8601,
          end_time: booking.slot.end_time.iso8601,
          travel_time: booking.slot.travel_time,
          booking_status: booking.status,
          trainer_name: booking.slot.trainer.name,
          event_type: 'booking'
        }
      end
    end
  end
end
