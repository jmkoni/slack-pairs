RSpec.describe SlackPairs::ChannelInviter do
  subject(:inviter) { described_class.new(config: config, client: SlackPairs::Client.new(config: config, web_client: web_client)) }

  let(:config) { test_config }
  let(:web_client) { double(Slack::Web::Client) }

  def add(channel_name, current_channel_name: "general", channel_id: "6890")
    inviter.call(user_id: "1235", channel_id: channel_id, current_channel_name: current_channel_name, channel_name: channel_name)
  end

  def expect_ephemeral(text)
    expect(web_client).to receive(:chat_postEphemeral).with({channel: "6890", user: "1235", text: text})
  end

  it "sends the help message" do
    help = SlackPairs::Messages.help_message(channels: config.channels)
    expect(web_client).to receive(:chat_postEphemeral).with({channel: "6890", user: "1235", blocks: help})

    add("HELP")
  end

  it "sends the help message via direct message" do
    help = SlackPairs::Messages.help_message(channels: config.channels)
    allow(web_client).to receive(:conversations_open).with(users: "1235").and_return(conversation(2))
    expect(web_client).to receive(:chat_postMessage).with({channel: 2, blocks: help})

    add("HELP", current_channel_name: "directmessage", channel_id: "2")
  end

  it "tells the user if the channel isn't in the list" do
    expect_ephemeral("I could not find that channel. Please check the name against \"help\".")

    add("lolnope")
  end

  it "tells the user via direct message if the channel isn't in the list" do
    allow(web_client).to receive(:conversations_open).with(users: "1235").and_return(conversation(2))
    expect(web_client).to receive(:chat_postMessage).with({channel: 2, text: "I could not find that channel. Please check the name against \"help\"."})

    add("test", current_channel_name: "directmessage", channel_id: "2")
  end

  it "adds the user to the channel, ignoring case" do
    expect(web_client).to receive(:conversations_invite).with({channel: "C01SYB3QMNW", users: "1235"})

    add("BiPoc")
  end

  it "treats a dash as an underscore" do
    expect(web_client).to receive(:conversations_invite).with({channel: "C0257UWRF8A", users: "1235"})

    add("dungeons-and_dragons")
  end

  it "tells the user if Slack can't find the channel" do
    allow(web_client).to receive(:conversations_invite).and_raise(Slack::Web::Api::Errors::ChannelNotFound.new("bipoc"))
    expect_ephemeral("I could not find that channel. Please check the name against \"help\" or contact Jennifer with channel name: bipoc.")

    add("BiPoc")
  end

  it "tells the user if they are already in the channel" do
    allow(web_client).to receive(:conversations_invite).and_raise(Slack::Web::Api::Errors::AlreadyInChannel.new("bipoc"))
    expect_ephemeral("Slack seems to think you are already in that channel! Please check your existing channel list for #bipoc.")

    add("BiPoc")
  end

  it "tells the user about an unexpected error and re-raises it" do
    allow(web_client).to receive(:conversations_invite).and_raise(Slack::Web::Api::Errors::ChannelCannotBeUnshared.new("oh no"))
    expect_ephemeral("There was an error! Please check bipoc against list in help.\nIf it looks like a bug, please copy and send this message to Jennifer:\noh no")

    expect { add("BiPoc") }.to raise_error(Slack::Web::Api::Errors::ChannelCannotBeUnshared)
  end
end
