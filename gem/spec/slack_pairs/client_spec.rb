RSpec.describe SlackPairs::Client do
  subject(:client) { described_class.new(config: config, web_client: web_client) }

  let(:config) { test_config.tap { |c| c.ignored_user_ids = ["UBOT"] } }
  let(:web_client) { double(Slack::Web::Client) }

  it "returns channel members, excluding ignored users" do
    allow(web_client).to receive(:conversations_members)
      .with(channel: "C1", limit: 10_000)
      .and_return(OpenStruct.new(members: ["U1", "UBOT", "U2"]))

    expect(client.channel_members("C1")).to eq(["U1", "U2"])
  end

  it "opens a group DM and posts blocks to it" do
    allow(web_client).to receive(:conversations_open).with(users: "123,456").and_return(conversation(2))
    expect(web_client).to receive(:chat_postMessage).with(channel: 2, blocks: [:blocks])

    client.message_group(["123", "456"], blocks: [:blocks])
  end

  describe "#reply" do
    it "replies with an ephemeral message in a channel" do
      requester = SlackPairs::Requester.new(user_id: "U1", channel_id: "C1", channel_name: "general")
      expect(web_client).to receive(:chat_postEphemeral).with(channel: "C1", user: "U1", text: "hi")

      client.reply(to: requester, text: "hi")
    end

    it "replies with a DM when the command came from a DM" do
      requester = SlackPairs::Requester.new(user_id: "U1", channel_id: "D1", channel_name: "directmessage")
      allow(web_client).to receive(:conversations_open).with(users: "U1").and_return(conversation(2))
      expect(web_client).to receive(:chat_postMessage).with(channel: 2, text: "hi")

      client.reply(to: requester, text: "hi")
    end
  end
end
