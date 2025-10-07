class NotificationsController < ApplicationController
  def index
    @notifications = Current.user.notifications.recent.limit(20)
    @unread_count = Current.user.notifications.unread.count
  end

  def mark_as_read
    @notification = Current.user.notifications.find(params[:id])
    @notification.mark_as_read!
    
    # Broadcast the updated notification count
    broadcast_notification_count
    
    respond_to do |format|
      format.turbo_stream { 
        render turbo_stream: [
          turbo_stream.remove(@notification),
          turbo_stream.replace("notification_count", partial: "notifications/notification_count", locals: { user: Current.user }),
          turbo_stream.replace("notification_count_mobile", partial: "notifications/notification_count", locals: { user: Current.user })
        ]
      }
      format.html { redirect_to notifications_path }
    end
  end

  def mark_all_as_read
    Current.user.notifications.unread.update_all(read: true)
    
    # Broadcast the updated notification count
    broadcast_notification_count
    
    respond_to do |format|
      format.turbo_stream { 
        render turbo_stream: [
          turbo_stream.replace("notifications", partial: "notifications/notification_list", locals: { user: Current.user }),
          turbo_stream.replace("notification_count", partial: "notifications/notification_count", locals: { user: Current.user }),
          turbo_stream.replace("notification_count_mobile", partial: "notifications/notification_count", locals: { user: Current.user })
        ]
      }
      format.html { redirect_to notifications_path }
    end
  end

  private

  def broadcast_notification_count
    # Broadcast updated notification count to both desktop and mobile headers
    Turbo::StreamsChannel.broadcast_replace_to(
      "user_#{Current.user.id}_notifications",
      target: "notification_count",
      partial: "notifications/notification_count",
      locals: { user: Current.user }
    )
    
    Turbo::StreamsChannel.broadcast_replace_to(
      "user_#{Current.user.id}_notifications",
      target: "notification_count_mobile",
      partial: "notifications/notification_count",
      locals: { user: Current.user }
    )
  end
end
