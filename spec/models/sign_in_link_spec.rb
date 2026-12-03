require "rails_helper"

RSpec.describe SignInLink do
  let(:user) { User.create!(email: "ada@example.com") }
  let(:client) { instance_double(SlackPairs::Client) }
  let(:link) { described_class.new(user, client: client) }

  it "DMs the link to the Slack user with the account's email" do
    allow(client).to receive(:user_id_for_email).with("ada@example.com").and_return("U1")
    expect(client).to receive(:private_message).with("U1", text: include("https://example.com/sign_in?token=abc", "15 minutes"))

    expect(link.deliver("https://example.com/sign_in?token=abc")).to be(true)
  end

  it "sends nothing when no Slack user has the email" do
    allow(client).to receive(:user_id_for_email).and_return(nil)
    expect(client).not_to receive(:private_message)

    expect(link.deliver("https://example.com/sign_in?token=abc")).to be(false)
  end

  it "generates a token that signs the user in" do
    expect(User.find_by_token_for(:sign_in, link.token)).to eq(user)
  end
end
