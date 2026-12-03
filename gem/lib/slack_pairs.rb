require "date"
require "logger"
require "slack-ruby-client"

require_relative "slack_pairs/version"
require_relative "slack_pairs/configuration"
require_relative "slack_pairs/requester"
require_relative "slack_pairs/grouper"
require_relative "slack_pairs/messages"
require_relative "slack_pairs/client"
require_relative "slack_pairs/matchmaker"
require_relative "slack_pairs/channel_inviter"
require_relative "slack_pairs/mod_messenger"

module SlackPairs
  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield configuration
    end

    def reset_configuration!
      @configuration = Configuration.new
    end
  end
end
