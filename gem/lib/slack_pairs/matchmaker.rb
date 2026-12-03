module SlackPairs
  # On the first Monday of the month, groups the pairing and groups channels' members
  # and introduces each group in a group DM.
  class Matchmaker
    PAIR_SIZE = 2
    GROUP_SIZE = 4

    def initialize(config: SlackPairs.configuration, client: Client.new(config: config))
      @config = config
      @client = client
    end

    def run(date: Date.today)
      logger.info("Running SlackPairs::Matchmaker")
      return unless first_monday?(date)

      create_pairs if configured?(config.pairing_channel)
      create_groups if configured?(config.groups_channel)
    end

    def create_pairs
      logger.info("It's the first Monday of the month! Generating pairs!")
      pairs = Grouper.balance_pairs(group(config.pairing_channel, size: PAIR_SIZE))
      introduce(pairs) { |pair| Messages.pair_message(pair: pair, channel_id: config.pairing_channel) }
      logger.info("Started conversations with #{pairs.count} pairs")
    end

    def create_groups
      logger.info("It's the first Monday of the month! Generating groups!")
      groups = Grouper.balance_groups(group(config.groups_channel, size: GROUP_SIZE))
      introduce(groups) { |group| Messages.group_message(group: group, channel_id: config.groups_channel) }
      logger.info("Started conversations with #{groups.count} groups")
    end

    private

    attr_reader :config, :client

    def group(channel_id, size:)
      members = client.channel_members(channel_id)
      return [] if members.length < PAIR_SIZE

      Grouper.group_members(members: members, group_size: size)
    end

    def introduce(groups)
      groups.each { |group| client.message_group(group, blocks: yield(group)) }
    end

    def first_monday?(date)
      date.monday? && date.mday <= 7
    end

    def configured?(channel_id)
      !channel_id.to_s.strip.empty?
    end

    def logger
      config.logger
    end
  end
end
