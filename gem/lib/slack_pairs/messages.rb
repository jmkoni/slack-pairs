module SlackPairs
  # Message templates in Slack's Block Kit format (https://api.slack.com/block-kit).
  module Messages
    module_function

    def pair_message(pair:, channel_id:)
      section(
        "pair_introduction",
        ":wave: Hi #{mentions(pair)}! You've both been paired up for a coffee chat from <##{channel_id}>! " \
        "Find a time to meet (Calendly is great for this) and have fun!"
      )
    end

    def group_message(group:, channel_id:)
      section(
        "group_introduction",
        ":wave: Hi #{mentions(group)}! You've been grouped up for a coffee chat from <##{channel_id}>! " \
        "Find a time to meet and have fun!"
      )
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

    def mentions(user_ids)
      to_sentence(user_ids.map { |user_id| "<@#{user_id}>" })
    end

    def to_sentence(words)
      return words.join(" and ") if words.length <= 2

      "#{words[0..-2].join(", ")}, and #{words.last}"
    end

    private_class_method :section, :mentions, :to_sentence
  end
end
