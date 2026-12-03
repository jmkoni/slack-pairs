module SignInHelpers
  def sign_in_as(user)
    post magic_link_path, params: {token: user.generate_token_for(:sign_in)}
  end

  # A stand-in for SlackPairs::Client in specs that don't care about Slack calls.
  def stub_slack_client
    instance_double(SlackPairs::Client).tap do |client|
      allow(SlackPairs::Client).to receive(:new).and_return(client)
    end
  end
end
