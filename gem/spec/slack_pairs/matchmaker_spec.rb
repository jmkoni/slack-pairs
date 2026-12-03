RSpec.describe SlackPairs::Matchmaker do
  subject(:matchmaker) { described_class.new(config: config, client: client) }

  let(:config) { test_config }
  let(:client) { instance_double(SlackPairs::Client) }
  let(:first_monday) { Date.new(2026, 12, 7) }

  before { allow(client).to receive(:channel_members).and_return((1..21).to_a) }

  it "pairs people if the pairing channel is set" do
    config.groups_channel = ""
    expect(client).to receive(:message_group).exactly(10).times

    matchmaker.run(date: first_monday)
  end

  it "groups people if the groups channel is set" do
    config.pairing_channel = nil
    expect(client).to receive(:message_group).exactly(6).times

    matchmaker.run(date: first_monday)
  end

  it "introduces each pair with the pair message" do
    config.groups_channel = nil
    allow(client).to receive(:channel_members).and_return(["U1", "U2"])
    introductions = []
    allow(client).to receive(:message_group) { |pair, blocks:| introductions << [pair, blocks] }

    matchmaker.run(date: first_monday)

    expect(introductions.size).to eq(1)
    pair, blocks = introductions.first
    expect(pair).to contain_exactly("U1", "U2")
    expect(blocks).to eq(SlackPairs::Messages.pair_message(pair: pair, channel_id: "CPAIRS"))
  end

  it "doesn't pair people if there is only one person in the channel" do
    config.groups_channel = nil
    allow(client).to receive(:channel_members).and_return(["U1"])
    expect(client).not_to receive(:message_group)

    matchmaker.run(date: first_monday)
  end

  it "does nothing except on the first Monday of the month" do
    expect(client).not_to receive(:channel_members)

    matchmaker.run(date: first_monday + 7)
    matchmaker.run(date: first_monday + 1)
  end
end
