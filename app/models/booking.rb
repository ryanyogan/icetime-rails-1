class Booking < ApplicationRecord
  belongs_to :user
  belongs_to :slot
  
  validates :status, inclusion: { in: %w[pending approved rejected cancelled] }
  validate :slot_not_full, on: :create
  validate :user_is_skater
  validate :slot_is_open
  
  # Real-time broadcasts - we'll handle this in the controller instead
  # after_create_commit -> { broadcast_append_to slot, target: "bookings" }
  # after_update_commit -> { broadcast_replace_to slot }
  # after_destroy_commit -> { broadcast_remove_to slot }
  
  scope :confirmed, -> { where(status: "approved") }
  scope :approved, -> { where(status: "approved") }
  scope :pending, -> { where(status: "pending") }
  scope :rejected, -> { where(status: "rejected") }
  
  private
  
  def slot_not_full
    if slot&.full?
      errors.add(:base, "This slot is already full")
    end
  end

  def can_chat?
    approved?
  end

  def approved?
    status == "approved"
  end

  def pending?
    status == "pending"
  end

  def rejected?
    status == "rejected"
  end
  
  def user_is_skater
    unless user&.skater?
      errors.add(:user, "must be a skater")
    end
  end
  
  def slot_is_open
    unless slot&.status == "open"
      errors.add(:slot, "is not available for booking")
    end
  end
end
