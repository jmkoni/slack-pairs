# Session-based sign-in. Controllers call require_sign_in to restrict access to signed-in admins.
module Authentication
  extend ActiveSupport::Concern

  included do
    helper_method :current_user, :signed_in?
  end

  private

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = User.find_by(id: session[:user_id])
  end

  def signed_in?
    current_user.present?
  end

  def require_sign_in
    redirect_to new_session_path, alert: "Please sign in first." unless signed_in?
  end

  def sign_in(user)
    reset_session # prevents session fixation
    session[:user_id] = user.id
    @current_user = user
  end

  def sign_out
    reset_session
    @current_user = nil
  end
end
