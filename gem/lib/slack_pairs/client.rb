module SlackPairs
  # The Slack API calls slack_pairs makes, wrapping Slack::Web::Client.
  class Client
    MAX_CHANNEL_MEMBERS = 10_000

    def initialize(config: SlackPairs.configuration, web_client: nil)
      @config = config
      @web_client = web_client || Slack::Web::Client.new(token: config.token)
    end

    # @return [Array<String>] member user IDs, minus Configuration#ignored_user_ids
    def channel_members(channel_id)
      members = web_client.conversations_members(channel: channel_id, limit: MAX_CHANNEL_MEMBERS).members
      members - config.ignored_user_ids
    end

    def real_name(user_id)
      web_client.users_info(user: user_id)["user"]["real_name"]
    end

    # Requires the users:read.email scope.
    #
    # @return [String, nil] the user ID, or nil if no Slack user has that email
    def user_id_for_email(email)
      web_client.users_lookupByEmail(email: email).user.id
    rescue Slack::Web::Api::Errors::UsersNotFound
      nil
    end

    # DMs one user without link previews, so Slack doesn't fetch (and use up) one-time links.
    def private_message(user_id, text:)
      conversation = web_client.conversations_open(users: user_id)
      web_client.chat_postMessage(channel: conversation.channel.id, text: text, unfurl_links: false, unfurl_media: false)
    end

    # Opens a group DM with the given users and posts to it.
    def message_group(user_ids, text: nil, blocks: nil)
      conversation = web_client.conversations_open(users: user_ids.join(","))
      post_message(conversation.channel.id, text: text, blocks: blocks)
    end

    def post_message(channel_id, text: nil, blocks: nil)
      web_client.chat_postMessage(channel: channel_id, **content(text, blocks))
    end

    # Answers a slash command privately: as a DM if it was run in a DM, otherwise as an ephemeral message.
    #
    # @param to [Requester]
    def reply(to:, text: nil, blocks: nil)
      if to.direct_message?
        message_group([to.user_id], text: text, blocks: blocks)
      else
        web_client.chat_postEphemeral(channel: to.channel_id, user: to.user_id, **content(text, blocks))
      end
    end

    def invite(channel_id:, user_id:)
      web_client.conversations_invite(channel: channel_id, users: user_id)
    end

    private

    attr_reader :config, :web_client

    def content(text, blocks)
      text ? {text: text} : {blocks: blocks}
    end
  end
end
