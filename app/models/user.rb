class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy

  # Trainer associations
  has_many :slots, foreign_key: :trainer_id, dependent: :destroy

  # Skater associations
  has_many :bookings, dependent: :destroy
  has_many :booked_slots, through: :bookings, source: :slot

  # Message associations
  has_many :messages, dependent: :destroy

  # Notification associations
  has_many :notifications, dependent: :destroy

  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true
  validates :role, inclusion: { in: %w[trainer skater] }

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  def trainer?
    role == "trainer"
  end

  def skater?
    role == "skater"
  end
end
