require "rails_helper"

RSpec.describe SlackPairsConfiguration do
  it "builds the gem's configuration from the database" do
    Setting.current.update!(
      pairing_channel: "C0PAIRS", groups_channel: "C0GROUPS", mod_channel: "C0MODS",
      pair_size: 3, group_size: 5, pair_message: "Pair {mentions}", group_message: "Group {mentions}",
      contact_name: "the mods", ignored_user_ids: ["U0BOT"]
    )
    Channel.create!(name: "bipoc", slack_channel_id: "C01SYB3QMNW", description: "for anyone who identifies as BIPOC")

    config = described_class.build

    expect(config).to have_attributes(
      pairing_channel: "C0PAIRS", groups_channel: "C0GROUPS", mod_channel: "C0MODS",
      pair_size: 3, group_size: 5, pair_message: "Pair {mentions}", group_message: "Group {mentions}",
      contact_name: "the mods", ignored_user_ids: ["U0BOT"], logger: Rails.logger,
      channels: {bipoc: {channel_id: "C01SYB3QMNW", description: "for anyone who identifies as BIPOC"}}
    )
  end

  it "reads the Slack token from the environment" do
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with("SLACK_OAUTH_TOKEN").and_return("xoxb-test")

    expect(described_class.build.token).to eq("xoxb-test")
  end
end
