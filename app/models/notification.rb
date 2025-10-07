class Notification < ApplicationRecord
  belongs_to :user
  belongs_to :slot
  belongs_to :booking

  validates :notification_type, presence: true
  validates :title, presence: true
  validates :message, presence: true

  scope :unread, -> { where(read: false) }
  scope :recent, -> { order(created_at: :desc) }

  # For real-time updates
  broadcasts_to ->(notification) { "user_#{notification.user_id}_notifications" }, inserts_by: :prepend

  def mark_as_read!
    update!(read: true)
  end
end
