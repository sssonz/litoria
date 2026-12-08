class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user, :admin_signed_in?, :member_access?

private

def current_user
  return nil unless session[:user_id]

  @current_user ||= User.find_by(id: session[:user_id])
end

def admin_signed_in?
  current_user&.role == "admin"
end

def member_access?
  admin_signed_in? || current_user&.invited?
end

def require_member_access
  render "pages/coming_soon" unless member_access?
end

def visible_work_scope
  return Work.all if admin_signed_in?
  return Work.none unless member_access?

  Work.where(status: %w[ongoing completed]).or(Work.where(user_id: current_user.id))
end

def show_coming_soon_unless_admin
  render "pages/coming_soon" unless admin_signed_in?
end
end
