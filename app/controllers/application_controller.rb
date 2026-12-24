class ApplicationController < ActionController::Base
  include Pundit::Authorization

  allow_browser versions: :modern
  stale_when_importmap_changes

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  helper_method :current_user, :signed_in?

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end

  def signed_in?
    current_user.present?
  end

  def authenticate_user!
    redirect_to sign_in_path, alert: "Please sign in to continue." unless signed_in?
  end

  def user_not_authorized
    redirect_to root_path, alert: "You are not authorized to view that page."
  end
end
