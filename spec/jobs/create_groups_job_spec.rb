require "rails_helper"

RSpec.describe CreateGroupsJob do
  it "runs the matchmaker with the settings from the database" do
    Setting.current.update!(pairing_channel: "C0PAIRS", pair_size: 3)
    matchmaker = instance_double(SlackPairs::Matchmaker)
    allow(SlackPairs::Matchmaker).to receive(:new).and_return(matchmaker)
    expect(matchmaker).to receive(:run)

    CreateGroupsJob.perform

    expect(SlackPairs::Matchmaker).to have_received(:new).with(config: having_attributes(pairing_channel: "C0PAIRS", pair_size: 3))
  end
end
