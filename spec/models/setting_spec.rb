require "rails_helper"

RSpec.describe Setting do
  subject(:setting) { Setting.current }

  describe ".current" do
    it "creates the settings from the environment and defaults on first use" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("PAIRING_CHANNEL").and_return("C0PAIRS")

      expect(setting).to have_attributes(
        pairing_channel: "C0PAIRS",
        pair_size: 2,
        group_size: 4,
        pair_message: SlackPairs::Messages::DEFAULT_PAIR_MESSAGE,
        contact_name: "an admin",
        ignored_user_ids: []
      )
    end

    it "returns the same row every time" do
      expect(Setting.current).to eq(setting)
      expect(Setting.count).to eq(1)
    end
  end

  it "normalizes channel IDs and treats blank as unset" do
    setting.update!(pairing_channel: " c0abc ", groups_channel: "")

    expect(setting.reload).to have_attributes(pairing_channel: "C0ABC", groups_channel: nil)
  end

  it "rejects values that aren't channel IDs" do
    setting.mod_channel = "#mods"

    expect(setting).not_to be_valid
    expect(setting.errors[:mod_channel]).to include("must be a Slack channel ID, like C01ABC23DEF")
  end

  it "limits pair and group sizes" do
    setting.assign_attributes(pair_size: 1, group_size: 8)

    expect(setting).not_to be_valid
    expect(setting.errors.attribute_names).to contain_exactly(:pair_size, :group_size)
  end

  it "reads ignored user IDs from one-per-line text" do
    setting.ignored_user_ids_text = "u01abc\nU02DEF, U01ABC\n"

    expect(setting.ignored_user_ids).to eq(["U01ABC", "U02DEF"])
    expect(setting.ignored_user_ids_text).to eq("U01ABC\nU02DEF")
  end

  it "rejects ignored user IDs that aren't Slack user IDs" do
    setting.ignored_user_ids_text = "U01ABC @channitor"

    expect(setting).not_to be_valid
    expect(setting.errors[:ignored_user_ids].first).to include("@CHANNITOR")
  end
end
