# Builds the slack_pairs gem's configuration from the database, plus secrets from the environment.
module SlackPairsConfiguration
  module_function

  def build(setting: Setting.current)
    SlackPairs::Configuration.new.tap do |config|
      config.token = ENV["SLACK_OAUTH_TOKEN"]
      config.logger = Rails.logger
      config.pairing_channel = setting.pairing_channel
      config.groups_channel = setting.groups_channel
      config.mod_channel = setting.mod_channel
      config.pair_size = setting.pair_size
      config.group_size = setting.group_size
      config.pair_message = setting.pair_message
      config.group_message = setting.group_message
      config.contact_name = setting.contact_name
      config.ignored_user_ids = setting.ignored_user_ids
      config.channels = Channel.to_slack_pairs_channels
    end
  end
end
