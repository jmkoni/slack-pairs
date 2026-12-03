require "rails_helper"

RSpec.describe CreateGroupsJob do
  it "runs the matchmaker" do
    matchmaker = instance_double(SlackPairs::Matchmaker)
    allow(SlackPairs::Matchmaker).to receive(:new).and_return(matchmaker)
    expect(matchmaker).to receive(:run)

    CreateGroupsJob.perform
  end
end
