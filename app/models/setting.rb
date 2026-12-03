# The workspace's pairing and modbot settings. There is only ever one row; use Setting.current.
class Setting < ApplicationRecord
  # Slack group DMs hold at most 8 people, and a lone leftover member can push a group one over.
  SIZES = 2..7
  # Slack IDs are a type letter followed by capitals and digits, always including a digit.
  CHANNEL_ID = /\A[CG](?=[A-Z0-9]*\d)[A-Z0-9]+\z/
  USER_ID = /\A[UWB](?=[A-Z0-9]*\d)[A-Z0-9]+\z/

  normalizes :pairing_channel, :groups_channel, :mod_channel, with: ->(id) { id.strip.upcase.presence }
  normalizes :contact_name, with: ->(name) { name.strip }

  validates :pair_size, :group_size, inclusion: {in: SIZES, message: "must be between #{SIZES.min} and #{SIZES.max}"}
  validates :pair_message, :group_message, :contact_name, presence: true
  validates :pairing_channel, :groups_channel, :mod_channel,
    format: {with: CHANNEL_ID, message: "must be a Slack channel ID, like C01ABC23DEF"}, allow_nil: true
  validate :ignored_user_ids_are_slack_user_ids

  def self.current
    first || create!(
      pairing_channel: ENV["PAIRING_CHANNEL"],
      groups_channel: ENV["GROUPS_CHANNEL"],
      mod_channel: ENV["MOD_CHANNEL"],
      pair_message: SlackPairs::Messages::DEFAULT_PAIR_MESSAGE,
      group_message: SlackPairs::Messages::DEFAULT_GROUP_MESSAGE,
      contact_name: "an admin"
    )
  end

  # Form-friendly version of ignored_user_ids: one ID per line (commas and spaces also work).
  def ignored_user_ids_text
    ignored_user_ids.join("\n")
  end

  def ignored_user_ids_text=(text)
    self.ignored_user_ids = text.to_s.upcase.split(/[\s,]+/).compact_blank.uniq
  end

  private

  def ignored_user_ids_are_slack_user_ids
    invalid = ignored_user_ids.grep_v(USER_ID)
    errors.add(:ignored_user_ids, "must be Slack user IDs, like U01ABC23DEF (not #{invalid.to_sentence})") if invalid.any?
  end
end
