RSpec.describe SlackPairs::Messages do
  def section(block_id, text)
    [{type: "section", block_id: block_id, text: {type: "mrkdwn", text: text}}]
  end

  it "generates the pair message" do
    message = described_class.pair_message(pair: ["123", "456"], channel_id: "C123")

    expect(message).to eq section(
      "pair_introduction",
      ":wave: Hi <@123> and <@456>! You've both been paired up for a coffee chat from <#C123>! Find a time to meet (Calendly is great for this) and have fun!"
    )
  end

  it "generates the group message" do
    message = described_class.group_message(group: ["123", "456", "789"], channel_id: "C123")

    expect(message).to eq section(
      "group_introduction",
      ":wave: Hi <@123>, <@456>, and <@789>! You've been grouped up for a coffee chat from <#C123>! Find a time to meet and have fun!"
    )
  end

  it "fills in a custom template" do
    message = described_class.pair_message(pair: ["123", "456"], channel_id: "C123", template: "{mentions}: meet up! (from {channel}, {mentions})")

    expect(message).to eq section("pair_introduction", "<@123> and <@456>: meet up! (from <#C123>, <@123> and <@456>)")
  end

  it "keeps backslashes in a template literally" do
    message = described_class.group_message(group: ["123"], channel_id: "C1", template: 'C:\\0 {mentions}')

    expect(message.first[:text][:text]).to eq('C:\\0 <@123>')
  end

  it "generates the mod message" do
    message = described_class.mod_message(user_id: "U123", channel_id: "C123", channel_name: "fun_times", text: "something not great happened.")

    expect(message).to eq section("mod_message", "Message from <@U123>\nin <#C123> (fun_times):\nsomething not great happened.")
  end

  it "lists every channel in the help message" do
    channels = {
      aapi: {channel_id: "C1", description: "for Asian and Pacific Islander APers"},
      bipoc: {channel_id: "C2", description: "for anyone who identifies as BIPOC"}
    }

    expect(described_class.help_message(channels: channels)).to eq section(
      "help_message",
      "*aapi:* for Asian and Pacific Islander APers\n*bipoc:* for anyone who identifies as BIPOC\n"
    )
  end
end
