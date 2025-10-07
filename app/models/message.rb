class Message < ApplicationRecord
  belongs_to :user
  belongs_to :slot
  
  validates :body, presence: true, length: { maximum: 500 }
  
  # Broadcast new messages immediately
  after_create_commit -> { 
    broadcast_append_to [slot, "messages"],
                        partial: "messages/message",
                        locals: { message: self },
                        target: "messages"
  }
  
  def own_message?(current_user)
    user == current_user
  end
end
