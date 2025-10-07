class MessagesController < ApplicationController
  before_action :set_slot
  before_action :ensure_can_chat

  def create
    @message = @slot.messages.build(message_params)
    @message.user = Current.user
    
    if @message.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to @slot }
      end
    else
      respond_to do |format|
        format.turbo_stream { 
          render turbo_stream: turbo_stream.replace(
            "message-form", 
            partial: "messages/form", 
            locals: { slot: @slot, message: @message }
          )
        }
        format.html { redirect_to @slot, alert: "Message could not be sent" }
      end
    end
  end
  
  private
  
  def set_slot
    @slot = Slot.find(params[:slot_id])
  end
  
  def message_params
    params.require(:message).permit(:body)
  end

  def ensure_can_chat
    unless @slot.can_user_chat?(Current.user)
      redirect_to @slot, alert: "You can only chat after your booking is approved"
    end
  end
end
