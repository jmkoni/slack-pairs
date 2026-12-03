module SlackPairs
  # Message templates in Slack's Block Kit format (https://api.slack.com/block-kit).
  module Messages
    module_function

    DEFAULT_PAIR_MESSAGE = ":wave: Hi {mentions}! You've both been paired up for a coffee chat from {channel}! " \
      "Find a time to meet (Calendly is great for this) and have fun!"
    DEFAULT_GROUP_MESSAGE = ":wave: Hi {mentions}! You've been grouped up for a coffee chat from {channel}! " \
      "Find a time to meet and have fun!"

    # @param template [String] see Configuration#pair_message
    def pair_message(pair:, channel_id:, template: DEFAULT_PAIR_MESSAGE)
      section("pair_introduction", fill(template, pair, channel_id))
    end

    # @param template [String] see Configuration#group_message
    def group_message(group:, channel_id:, template: DEFAULT_GROUP_MESSAGE)
      section("group_introduction", fill(template, group, channel_id))
    end

    def mod_message(user_id:, channel_id:, channel_name:, text:)
      section("mod_message", "Message from <@#{user_id}>\nin <##{channel_id}> (#{channel_name}):\n#{text}")
    end

    # @param channels [Hash] see Configuration#channels
    def help_message(channels:)
      section("help_message", channels.map { |name, channel| "*#{name}:* #{channel[:description]}\n" }.join)
    end

    def section(block_id, text)
      [{type: "section", block_id: block_id, text: {type: "mrkdwn", text: text}}]
    end

    # Block form so backslashes in the replacements aren't read as backreferences.
    def fill(template, user_ids, channel_id)
      template
        .gsub("{mentions}") { mentions(user_ids) }
        .gsub("{channel}") { "<##{channel_id}>" }
    end

    def mentions(user_ids)
      to_sentence(user_ids.map { |user_id| "<@#{user_id}>" })
    end

    def to_sentence(words)
      return words.join(" and ") if words.length <= 2

      "#{words[0..-2].join(", ")}, and #{words.last}"
    end

    private_class_method :section, :fill, :mentions, :to_sentence
  end
end
