require "rails_helper"

RSpec.describe "SlackPairs configuration" do
  let(:config) { SlackPairs.configuration }

  it "lists the private channels for /add-to-channel" do
    expect(config.channels[:bipoc]).to eq(channel_id: "C01SYB3QMNW", description: "for anyone who identifies as BIPOC")
    expect(config.channels.keys).to eq(config.channels.keys.sort)
  end

  it "ignores the workspace's bots" do
    expect(config.ignored_user_ids).to contain_exactly("U02F2U3RQKS", "U01URMWE2UB")
  end

  it "logs through Rails" do
    expect(config.logger).to eq(Rails.logger)
  end
end
