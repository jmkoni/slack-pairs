module SlackPairs
  # Workspace-specific settings. Channel IDs start with "C"; user IDs with "U".
  class Configuration
    # Slack bot OAuth token.
    attr_accessor :token

    # Channels whose members get paired or grouped.
    attr_accessor :pairing_channel, :groups_channel

    # Pairs are this size, with a lone leftover member folded into the last pair.
    attr_accessor :pair_size

    # Groups are at most this size, and evened out so sizes differ by at most one.
    attr_accessor :group_size

    # Introduction texts. "{mentions}" becomes the members ("<@U1>, <@U2>, and <@U3>");
    # "{channel}" becomes a link to the pairing or groups channel.
    attr_accessor :pair_message, :group_message

    # Channel that receives /mods messages; its members are listed by `/mods list`.
    attr_accessor :mod_channel

    # Private channels users can join via /add-to-channel, e.g.
    # { bipoc: { channel_id: "C123", description: "for anyone who identifies as BIPOC" } }
    attr_accessor :channels

    # Users (usually bots) never paired up or listed as mods.
    attr_accessor :ignored_user_ids

    # Who users are told to contact when something goes wrong.
    attr_accessor :contact_name

    attr_accessor :logger

    def initialize
      @pair_size = 2
      @group_size = 4
      @pair_message = Messages::DEFAULT_PAIR_MESSAGE
      @group_message = Messages::DEFAULT_GROUP_MESSAGE
      @channels = {}
      @ignored_user_ids = []
      @contact_name = "an admin"
      @logger = Logger.new($stdout)
    end
  end
end
