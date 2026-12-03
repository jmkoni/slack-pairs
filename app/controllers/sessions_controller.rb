# Asks for an admin's email and sends them a sign-in link by Slack DM.
class SessionsController < ApplicationController
  rate_limit to: 5, within: 10.minutes, only: :create, with: -> { redirect_to new_session_path, alert: "Too many attempts. Try again later." }

  def new
  end

  # Responds the same whether or not the email belongs to an admin, so it can't be used to discover accounts.
  def create
    user = User.find_by(email: params[:email].to_s)
    send_sign_in_link(user) if user

    redirect_to new_session_path, notice: "If that email belongs to an admin, we've sent a sign-in link to their Slack DMs."
  end

  def destroy
    sign_out
    redirect_to new_session_path, notice: "Signed out."
  end

  private

  def send_sign_in_link(user)
    link = SignInLink.new(user)
    delivered = link.deliver(magic_link_url(token: link.token))
    Rails.logger.warn("Sign-in link not sent: no Slack user for admin #{user.id}") unless delivered
  rescue Slack::Web::Api::Errors::SlackError => e
    Rails.logger.error("Sign-in link not sent for admin #{user.id}: #{e.message}")
  end
end
