module SlackPairs
  # The user who ran a slash command, and the channel they ran it in.
  Requester = Data.define(:user_id, :channel_id, :channel_name) do
    def direct_message?
      channel_name == "directmessage"
    end
  end
end
