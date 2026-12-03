module SlackPairs
  # Handles /add-to-channel: invites the user to one of Configuration#channels, or replies with help.
  class ChannelInviter
    NOT_FOUND = "I could not find that channel. Please check the name against \"help\"."

    def initialize(config: SlackPairs.configuration, client: Client.new(config: config))
      @config = config
      @client = client
    end

    # @param current_channel_name [String] where the command was run ("directmessage" for a DM)
    # @param channel_name [String] the command text: a channel name from Configuration#channels, or "help"
    def call(user_id:, channel_id:, current_channel_name:, channel_name:)
      requester = Requester.new(user_id: user_id, channel_id: channel_id, channel_name: current_channel_name)
      name = normalize(channel_name)

      if name == :help
        client.reply(to: requester, blocks: Messages.help_message(channels: config.channels))
      elsif config.channels.key?(name)
        client.invite(channel_id: config.channels[name][:channel_id], user_id: user_id)
      else
        client.reply(to: requester, text: NOT_FOUND)
      end
    rescue Slack::Web::Api::Errors::ChannelNotFound
      client.reply(to: requester, text: channel_not_found_message(name))
    rescue Slack::Web::Api::Errors::AlreadyInChannel
      client.reply(to: requester, text: already_in_channel_message(name))
    rescue => e
      client.reply(to: requester, text: unexpected_error_message(name, e))
      raise
    end

    private

    attr_reader :config, :client

    def normalize(channel_name)
      channel_name.strip.downcase.tr("-", "_").to_sym
    end

    def channel_not_found_message(name)
      "I could not find that channel. Please check the name against \"help\" or contact #{config.contact_name} " \
        "with channel name: #{name}."
    end

    def already_in_channel_message(name)
      "Slack seems to think you are already in that channel! Please check your existing channel list for ##{name}."
    end

    def unexpected_error_message(name, error)
      "There was an error! Please check #{name} against list in help.\n" \
        "If it looks like a bug, please copy and send this message to #{config.contact_name}:\n#{error.message}"
    end
  end
end
