require "rails_helper"

RSpec.describe "/add-to-channel webhook", type: :request do
  let(:params) { {user_id: "U1", channel_id: "C0GENERAL", channel_name: "general", text: "bipoc"} }
  let(:inviter) { instance_double(SlackPairs::ChannelInviter, call: nil) }

  before do
    Channel.create!(name: "bipoc", slack_channel_id: "C01SYB3QMNW", description: "for anyone who identifies as BIPOC")
    allow(SlackPairs::ChannelInviter).to receive(:new).and_return(inviter)
  end

  it "rejects requests without a valid Slack signature" do
    post channels_path, params: params

    expect(response).to have_http_status(:forbidden)
    expect(inviter).not_to have_received(:call)
  end

  it "invites the user using the channels from the database" do
    allow_any_instance_of(Slack::Events::Request).to receive(:verify!).and_return(true)

    post channels_path, params: params

    expect(response).to have_http_status(:accepted)
    expect(SlackPairs::ChannelInviter).to have_received(:new).with(config: having_attributes(channels: include(:bipoc)))
    expect(inviter).to have_received(:call).with(user_id: "U1", channel_id: "C0GENERAL", channel_name: "bipoc", current_channel_name: "general")
  end
end
