module SlackPairs
  # Handles /mods: forwards the user's message to the mod channel, or lists the mods for "/mods list".
  class ModMessenger
    SENT = "Your message has been sent to the mods. Want to see the current mods? Type `/mods list`."

    def initialize(config: SlackPairs.configuration, client: Client.new(config: config))
      @config = config
      @client = client
    end

    def call(user_id:, channel_id:, channel_name:, text:)
      requester = Requester.new(user_id: user_id, channel_id: channel_id, channel_name: channel_name)
      return list_mods(requester) if text == "list"

      client.post_message(config.mod_channel, blocks: mod_message(requester, text))
      client.reply(to: requester, text: SENT)
    rescue => e
      client.reply(to: requester, text: "There was an error! Please copy and send this message to #{config.contact_name}:\n#{e.message}")
      raise
    end

    # @return [Array<String>] real names of the mod channel's members
    def current_mods
      client.channel_members(config.mod_channel).map { |user_id| client.real_name(user_id) }
    end

    private

    attr_reader :config, :client

    def list_mods(requester)
      client.reply(to: requester, text: "The current mods are: #{current_mods.join(", ")}")
    end

    def mod_message(requester, text)
      Messages.mod_message(
        user_id: requester.user_id,
        channel_id: requester.channel_id,
        channel_name: requester.channel_name,
        text: text
      )
    end
  end
end
