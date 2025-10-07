class BookingsController < ApplicationController
  before_action :set_slot
  before_action :ensure_skater
  
  def create
    @booking = @slot.bookings.build(user: Current.user, status: "confirmed")
    
    if @booking.save
      redirect_to @slot, notice: "✓ You've claimed this spot!"
    else
      redirect_to @slot, alert: @booking.errors.full_messages.join(", ")
    end
  end
  
  def destroy
    @booking = @slot.bookings.find(params[:id])
    
    if @booking.user == Current.user || @slot.trainer == Current.user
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
