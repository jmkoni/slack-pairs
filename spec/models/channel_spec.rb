require "rails_helper"

RSpec.describe Channel do
  def build_channel(**attributes)
    Channel.new(name: "bipoc", slack_channel_id: "C01SYB3QMNW", description: "for anyone who identifies as BIPOC", **attributes)
  end

  it "stores names the way /add-to-channel reads them" do
    expect(build_channel(name: " Dungeons-and-Dragons ").name).to eq("dungeons_and_dragons")
  end

  it "requires a unique name" do
    build_channel.save!

    expect(build_channel).not_to be_valid
  end

  it "reserves the name help" do
    expect(build_channel(name: "help")).not_to be_valid
  end

  it "rejects names /add-to-channel can't match" do
    expect(build_channel(name: "d&d")).not_to be_valid
  end

  it "requires a Slack channel ID" do
    expect(build_channel(slack_channel_id: "general")).not_to be_valid
    expect(build_channel(slack_channel_id: "c01syb3qmnw")).to be_valid
  end

  it "converts to the gem's channel list, ordered by name" do
    build_channel(name: "wakanda", slack_channel_id: "C2", description: "for Black APers").save!
    build_channel(name: "aapi", slack_channel_id: "C1", description: "for Asian and Pacific Islander APers").save!

    expect(Channel.to_slack_pairs_channels).to eq(
      aapi: {channel_id: "C1", description: "for Asian and Pacific Islander APers"},
      wakanda: {channel_id: "C2", description: "for Black APers"}
    )
    expect(Channel.to_slack_pairs_channels.keys).to eq([:aapi, :wakanda])
  end
end
