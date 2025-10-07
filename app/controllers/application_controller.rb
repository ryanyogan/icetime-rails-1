class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Turbo optimization headers
  before_action :set_turbo_headers
  before_action :set_cache_headers

  private

  def set_turbo_headers
    # Enable Turbo morphing
    response.headers['Turbo-Morph'] = 'true'
    
    # Set Turbo frame headers for better performance
    if request.headers['Turbo-Frame']
      response.headers['Turbo-Frame'] = request.headers['Turbo-Frame']
    end
  end

  def set_cache_headers
    # Set appropriate cache headers for different content types
    if turbo_frame_request?
      # Cache turbo frames for better performance
      response.headers['Cache-Control'] = 'private, max-age=300' # 5 minutes
    elsif request.path == root_path
      # Cache dashboard for better performance
      response.headers['Cache-Control'] = 'private, max-age=60' # 1 minute
    else
      # Default cache headers
      response.headers['Cache-Control'] = 'private, max-age=0, must-revalidate'
    end
  end
end
