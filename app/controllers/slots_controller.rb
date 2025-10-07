class SlotsController < ApplicationController
  before_action :require_trainer, except: [ :index, :show ]
  before_action :set_slot, only: [ :show, :edit, :update, :destroy ]
  before_action :authorize_trainer, only: [ :edit, :update, :destroy ]


  def index
    @slots = if Current.user.trainer?
               Current.user.slots.upcoming
    else
               Slot.open.upcoming
    end
    
    # Enable Turbo Stream updates for slots index
    respond_to do |format|
      format.html
      format.turbo_stream { render turbo_stream: turbo_stream.replace("slots-index", template: "slots/index") }
    end
  end

  def show
    # Load the slot with necessary associations
    @slot = Slot.includes(:trainer, :bookings, :messages).find(params[:id])
  end

  def new
    @slot = Slot.new(
      start_time: 1.day.from_now.change(hour: 18, min: 0),
      end_time: 1.day.from_now.change(hour: 20, min: 0)
    )
  end

  def create
    @slot = Current.user.slots.build(slot_params)

    if @slot.save
      redirect_to @slot, notice: "Training slot created successfully!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @slot.update(slot_params)
      redirect_to @slot, notice: "Slot updated successfully!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @slot.destroy
    redirect_to slots_path, notice: "Slot deleted"
  end

  private

  def set_slot
    @slot = Slot.find(params[:id])
  end

  def slot_params
    params.require(:slot).permit(:start_time, :end_time, :location, :capacity, :description, :status, :travel_time, :fee)
  end

  def require_trainer
    unless Current.user.trainer?
      redirect_to root_path, alert: "Only trainers can perform this action"
    end
  end

  def authorize_trainer
    unless @slot.trainer == Current.user
      redirect_to root_path, alert: "Not authorized"
    end
  end
end
