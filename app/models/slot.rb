class Slot < ApplicationRecord
  belongs_to :trainer, class_name: "User"
  has_many :bookings, dependent: :destroy
  has_many :skaters, through: :bookings, source: :user
  has_many :messages, dependent: :destroy

  validates :start_time, :end_time, :location, :capacity, :fee, presence: true
  validates :capacity, numericality: { greater_than: 0 }
  validates :travel_time, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :fee, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: %w[open closed cancelled] }

  validate :end_time_after_start_time

  scope :upcoming, -> { where("start_time > ?", Time.current).order(start_time: :asc) }
  scope :open, -> { where(status: "open") }

  # For real-time updates
  broadcasts_to ->(slot) { "slots" }, inserts_by: :prepend

  def formatted_time
    "#{start_time.strftime('%b %d, %I:%M %p')} - #{end_time.strftime('%I:%M %p')}"
  end

  def formatted_date
    start_time.strftime('%a, %b %d')
  end

  def formatted_time_range
    "#{start_time.strftime('%I:%M %p')} - #{end_time.strftime('%I:%M %p')}"
  end

  def available_spots
    capacity - bookings.approved.count
  end

  def full?
    available_spots <= 0
  end

  def booked_by?(user)
    bookings.approved.exists?(user: user)
  end

  def requested_by?(user)
    bookings.pending.exists?(user: user)
  end

  def can_user_chat?(user)
    return true if trainer == user
    bookings.approved.exists?(user: user)
  end

  def travel_time_display
    return "No travel time" if travel_time.blank? || travel_time == 0
    "#{travel_time} min travel"
  end

  def total_duration
    duration = (end_time - start_time) / 1.minute
    duration += travel_time if travel_time.present?
    duration
  end

  def start_time_with_travel
    return start_time if travel_time.blank? || travel_time == 0
    start_time - travel_time.minutes
  end

  def end_time_with_travel
    return end_time if travel_time.blank? || travel_time == 0
    end_time + travel_time.minutes
  end

  def fee_display
    "$#{'%.2f' % fee}"
  end

  def total_fee_for_user(user)
    return 0 unless booked_by?(user)
    fee
  end

  private
  def end_time_after_start_time
    return if end_time.blank? || start_time.blank?

    if end_time <= start_time
      errors.add(:end_time, "must be after start time")
    end
  end
end
