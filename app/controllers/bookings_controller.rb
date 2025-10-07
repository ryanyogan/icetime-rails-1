class BookingsController < ApplicationController
  before_action :set_slot
  before_action :ensure_skater, only: [:create]
  
  def create
    @booking = @slot.bookings.build(user: Current.user, status: "pending")

    if @booking.save
      # Enqueue notification job
      BookingNotificationJob.perform_later(@booking, "request_created")
      redirect_to @slot, notice: "✓ Request sent! Waiting for trainer approval."
    else
      redirect_to @slot, alert: @booking.errors.full_messages.join(", ")
    end
  end

  def approve
    @booking = @slot.bookings.find(params[:id])
    
    if @slot.trainer == Current.user && @booking.update(status: "approved")
      BookingNotificationJob.perform_later(@booking, "request_approved")
      redirect_to @slot, notice: "✓ Booking approved!"
    else
      redirect_to @slot, alert: "Not authorized or unable to approve"
    end
  end

  def reject
    @booking = @slot.bookings.find(params[:id])
    
    if @slot.trainer == Current.user && @booking.update(status: "rejected")
      BookingNotificationJob.perform_later(@booking, "request_rejected")
      redirect_to @slot, notice: "Booking rejected"
    else
      redirect_to @slot, alert: "Not authorized or unable to reject"
    end
  end
  
  def destroy
    @booking = @slot.bookings.find(params[:id])
    
    if @booking.user == Current.user || @slot.trainer == Current.user
      # Trigger notification before destroying
      if @booking.user == Current.user
        # Skater is cancelling - notify about fee
        BookingNotificationJob.perform_later(@booking, "booking_cancelled")
      else
        # Trainer is cancelling - notify all skaters
        @slot.bookings.approved.each do |booking|
          BookingNotificationJob.perform_later(booking, "slot_cancelled")
        end
      end
      
      @booking.destroy
      redirect_to @slot, notice: "Booking cancelled"
    else
      redirect_to @slot, alert: "Not authorized"
    end
  end
  
  private
  
  def set_slot
    @slot = Slot.find(params[:slot_id])
  end
  
  def ensure_skater
    unless Current.user.skater?
      redirect_to @slot, alert: "Only skaters can book slots"
    end
  end
end
