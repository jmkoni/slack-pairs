RSpec.describe SlackPairs::ModMessenger do
  subject(:messenger) { described_class.new(config: config, client: SlackPairs::Client.new(config: config, web_client: web_client)) }

  let(:config) { test_config.tap { |c| c.ignored_user_ids = ["UMODBOT"] } }
  let(:web_client) { double(Slack::Web::Client) }
  let(:sent) { "Your message has been sent to the mods. Want to see the current mods? Type `/mods list`." }

  def mod_message(channel_name)
    SlackPairs::Messages.mod_message(user_id: "123", channel_id: "345", channel_name: channel_name, text: "something is awry")
  end

  def send_message(channel_name: "test", text: "something is awry")
    messenger.call(user_id: "123", channel_id: "345", channel_name: channel_name, text: text)
  end

  it "posts to the mod channel and confirms to the user" do
    expect(web_client).to receive(:chat_postMessage).with(channel: "678", blocks: mod_message("test"))
    expect(web_client).to receive(:chat_postEphemeral).with(channel: "345", user: "123", text: sent)

    send_message
  end

  it "confirms via direct message when sent from a DM" do
    expect(web_client).to receive(:chat_postMessage).with(channel: "678", blocks: mod_message("directmessage"))
    allow(web_client).to receive(:conversations_open).with(users: "123").and_return(conversation(2))
    expect(web_client).to receive(:chat_postMessage).with(channel: 2, text: sent)

    send_message(channel_name: "directmessage")
  end

  it "tells the user about an error and re-raises it" do
    error = StandardError.new("test")
    allow(web_client).to receive(:chat_postMessage).and_raise(error)
    expect(web_client).to receive(:chat_postEphemeral).with(channel: "345", user: "123", text: "There was an error! Please copy and send this message to Jennifer:\ntest")

    expect { send_message }.to raise_error(error)
  end

  it "lists the mods, excluding ignored users" do
    allow(web_client).to receive(:conversations_members).and_return(OpenStruct.new(members: ["U1", "UMODBOT", "U2"]))
    allow(web_client).to receive(:users_info).with(user: "U1").and_return({"user" => {"real_name" => "Ada Lovelace"}})
    allow(web_client).to receive(:users_info).with(user: "U2").and_return({"user" => {"real_name" => "Grace Hopper"}})
    expect(web_client).to receive(:chat_postEphemeral).with(channel: "345", user: "123", text: "The current mods are: Ada Lovelace, Grace Hopper")

    send_message(text: "list")
  end
end
