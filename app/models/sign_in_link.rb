# Sends a user a one-time sign-in link as a Slack DM from the bot.
class SignInLink
  def initialize(user, client: SlackPairs::Client.new(config: SlackPairsConfiguration.build))
    @user = user
    @client = client
  end

  def token
    @token ||= user.generate_token_for(:sign_in)
  end

  # @param url [String] the sign-in URL, containing #token
  # @return [Boolean] whether a Slack user with the account's email was found and messaged
  def deliver(url)
    slack_user_id = client.user_id_for_email(user.email)
    return false unless slack_user_id

    client.private_message(slack_user_id, text: message(url))
    true
  end

  private

  attr_reader :user, :client

  def message(url)
    minutes = User::SIGN_IN_LINK_LIFETIME.in_minutes.to_i
    "Here's your link to sign in to slack-pairs. It works once and expires in #{minutes} minutes:\n#{url}"
  end
end
