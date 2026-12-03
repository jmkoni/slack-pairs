require "rails_helper"

RSpec.describe "/mods webhook", type: :request do
  let(:params) { {user_id: "U1", channel_id: "C0GENERAL", channel_name: "general", text: "something is awry"} }
  let(:messenger) { instance_double(SlackPairs::ModMessenger, call: nil) }

  before do
    Setting.current.update!(mod_channel: "C0MODS", contact_name: "the mods")
    allow(SlackPairs::ModMessenger).to receive(:new).and_return(messenger)
  end

  it "rejects requests without a valid Slack signature" do
    post mod_index_path, params: params

    expect(response).to have_http_status(:forbidden)
    expect(messenger).not_to have_received(:call)
  end

  it "forwards the message using the settings from the database" do
    allow_any_instance_of(Slack::Events::Request).to receive(:verify!).and_return(true)

    post mod_index_path, params: params

    expect(response).to have_http_status(:accepted)
    expect(SlackPairs::ModMessenger).to have_received(:new).with(config: having_attributes(mod_channel: "C0MODS", contact_name: "the mods"))
    expect(messenger).to have_received(:call).with(user_id: "U1", channel_id: "C0GENERAL", channel_name: "general", text: "something is awry")
  end
end
