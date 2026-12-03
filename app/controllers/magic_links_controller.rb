# Signs an admin in from the one-time link in their Slack DM.
#
# Opening the link only shows a confirm button: Slack (and some browsers) fetch links ahead of time,
# which would otherwise use the link up before the admin clicks it.
class MagicLinksController < ApplicationController
  def show
    @token = params[:token]
  end

  def create
    user = User.find_by_token_for(:sign_in, params[:token].to_s)
    return redirect_to(new_session_path, alert: "That sign-in link is invalid, expired, or already used.") unless user

    user.record_sign_in!
    sign_in(user)
    redirect_to admin_root_path, notice: "Signed in as #{user.email}."
  end
end
