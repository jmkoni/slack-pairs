# slack_pairs

A self-hosted [Donut](https://www.donut.com/) alternative for Slack. `slack_pairs`:

- shuffles a channel's members into pairs (or groups of 4) on the first Monday of the month, and opens a group DM introducing each one,
- handles a `/mods` slash command that forwards a user's message to a private mod channel (`/mods list` shows the mods),
- handles an `/add-to-channel` slash command that lets users join listed private channels (`/add-to-channel help` lists them).

It has no Rails dependency. The [slack-pairs app](https://github.com/jmkoni/slack-pairs) is a Rails wrapper that receives the slash-command webhooks.

## Installation

```ruby
gem "slack_pairs", github: "jmkoni/slack-pairs", glob: "gem/*.gemspec"
```

## Configuration

```ruby
SlackPairs.configure do |config|
  config.token = ENV["SLACK_OAUTH_TOKEN"]
  config.pairing_channel = "C0PAIRS1" # members are paired
  config.pair_size = 2                # default
  config.groups_channel = "C0GROUP1"  # members are grouped
  config.group_size = 4               # default; groups are evened out
  config.mod_channel = "C0MODS01"     # receives /mods messages
  config.contact_name = "Jennifer"    # shown in error messages
  config.ignored_user_ids = ["U0BOT"] # never paired or listed as a mod
  config.channels = {
    bipoc: {channel_id: "C01SYB3QMNW", description: "for anyone who identifies as BIPOC"}
  }

  # Optional. {mentions} becomes the members; {channel} links to the pairing or groups channel.
  config.pair_message = "Hi {mentions}! You've been paired up from {channel}."
  config.group_message = "Hi {mentions}! You've been grouped up from {channel}."
end
```

Leave `pairing_channel` or `groups_channel` unset to skip it. Nobody is ever left in a group of one: a lone leftover member joins the previous pair or group.

Instead of the global configuration, you can pass a `SlackPairs::Configuration` to each class, e.g. `SlackPairs::Matchmaker.new(config: config)`. The slack-pairs app does this to build it from its database on every run.

The bot needs the scopes listed in the app's [README](../README.md#deploying-to-slack); `users:read.email` is only needed for `Client#user_id_for_email`.

## Usage

```ruby
# Run daily (e.g. from cron); it only does anything on the first Monday of the month.
SlackPairs::Matchmaker.new.run

# From your slash-command webhook handlers, after verifying Slack's signature:
SlackPairs::ModMessenger.new.call(user_id:, channel_id:, channel_name:, text:)
SlackPairs::ChannelInviter.new.call(user_id:, channel_id:, current_channel_name:, channel_name:)
```

The grouping logic works on its own, without Slack:

```ruby
groups = SlackPairs::Grouper.group_members(members: %w[U1 U2 U3 U4 U5], group_size: 2)
SlackPairs::Grouper.balance_pairs(groups) #=> e.g. [["U4", "U1"], ["U5", "U3", "U2"]]
```

## Development

```sh
cd gem
bundle install
bundle exec rspec
bundle exec standardrb
```
