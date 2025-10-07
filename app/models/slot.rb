class Slot < ApplicationRecord
  belongs_to :trainer, class_name: "User"
  has_many :bookings, dependent: :destroy
  has_many :skaters, through: :bookings, source: :user
  has_many :messages, dependent: :destroy

  validates :start_time, :end_time, :location, :capacity, presence: true
  validates :capacity, numericality: { greater_than: 0 }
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
    capacity - bookings.confirmed.count
  end

  def full?
    available_spots <= 0
  end

  def booked_by?(user)
    bookings.confirmed.exists?(user: user)
  end

  private
  def end_time_after_start_time
    return if end_time.blank? || start_time.blank?

    if end_time <= start_time
      errors.add(:end_time, "must be after start time")
    end
  end
end
