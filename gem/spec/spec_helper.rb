require "ostruct"
require "slack_pairs"

module SlackPairsSpecHelpers
  def test_config
    SlackPairs::Configuration.new.tap do |config|
      config.pairing_channel = "CPAIRS"
      config.groups_channel = "CGROUPS"
      config.mod_channel = "678"
      config.contact_name = "Jennifer"
      config.logger = Logger.new(File::NULL)
      config.channels = {
        bipoc: {channel_id: "C01SYB3QMNW", description: "for anyone who identifies as BIPOC"},
        dungeons_and_dragons: {channel_id: "C0257UWRF8A", description: "if you want to play D&D"}
      }
    end
  end

  def conversation(id)
    OpenStruct.new(channel: OpenStruct.new(id: id))
  end
end

RSpec.configure do |config|
  config.include SlackPairsSpecHelpers

  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.disable_monkey_patching!
  config.order = :random
  Kernel.srand config.seed
end
