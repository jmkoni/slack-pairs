# An admin who can sign in to manage settings. Signs in with a one-time link sent by Slack DM; no password.
class User < ApplicationRecord
  SIGN_IN_LINK_LIFETIME = 15.minutes

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, uniqueness: true, format: {with: URI::MailTo::EMAIL_REGEXP}

  # Recording a sign-in changes last_signed_in_at, which invalidates every earlier link.
  generates_token_for :sign_in, expires_in: SIGN_IN_LINK_LIFETIME do
    last_signed_in_at
  end

  def record_sign_in!
    update!(last_signed_in_at: Time.current)
  end
end
