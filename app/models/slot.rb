class Slot < ApplicationRecord
  belongs_to :trainer, class_name: "User"

  validates :start_time, :end_time, :location, :capacity, presence: true
  validates :capacity, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: %w[open closed cancelled] }

  validate :end_time_after_start_time

  scope :upcoming, -> { where("start_time > ?", Time.current).order(start_time: :asc) }
  scope :open, -> { where(status: "open") }

  broadcasts_to ->(slot) { "slots" }, inserts_by: :prepend

  def formatted_date
    "#{start_time.strftime('%b %d, %I:%M %p')} - #{end_time.strftime('%I:%M %p')}"
  end

  def formatted_time
    start_time.strftime("%a, %b %d")
  end

  def formatted_time_range
    "#{start_time.strftime('%I:%M %p')} - #{end_time.strftime('%I:%M %p')}"
  end

  private
  def end_time_after_start_time
    return if end_time.blank? || start_time.blank?

    if end_time <= start_time
      errors.add(:end_time, "must be after start time")
    end
  end
end
