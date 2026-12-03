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

  describe "#user_id_for_email" do
    it "returns the Slack user's ID" do
      allow(web_client).to receive(:users_lookupByEmail).with(email: "ada@example.com")
        .and_return(OpenStruct.new(user: OpenStruct.new(id: "U1")))

      expect(client.user_id_for_email("ada@example.com")).to eq("U1")
    end

    it "returns nil when no Slack user has that email" do
      allow(web_client).to receive(:users_lookupByEmail).and_raise(Slack::Web::Api::Errors::UsersNotFound.new("users_not_found"))

      expect(client.user_id_for_email("nobody@example.com")).to be_nil
    end
  end

  it "sends a private message without link previews" do
    allow(web_client).to receive(:conversations_open).with(users: "U1").and_return(conversation(2))
    expect(web_client).to receive(:chat_postMessage).with(channel: 2, text: "https://example.com", unfurl_links: false, unfurl_media: false)

    client.private_message("U1", text: "https://example.com")
  end
end
