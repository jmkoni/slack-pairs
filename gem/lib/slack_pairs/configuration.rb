module SlackPairs
  # Workspace-specific settings. Channel IDs start with "C"; user IDs with "U".
  class Configuration
    # Slack bot OAuth token.
    attr_accessor :token

    # Channels whose members get paired (groups of 2) or grouped (groups of 4).
    attr_accessor :pairing_channel, :groups_channel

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
      @channels = {}
      @ignored_user_ids = []
      @contact_name = "an admin"
      @logger = Logger.new($stdout)
    end
  end
end
