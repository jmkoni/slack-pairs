# A private channel users can join with /add-to-channel.
class Channel < ApplicationRecord
  # Matches how /add-to-channel reads what users type (lowercased, dashes as underscores).
  NAME = /\A[a-z0-9_]+\z/

  normalizes :name, with: ->(name) { name.strip.downcase.tr("-", "_") }
  normalizes :slack_channel_id, with: ->(id) { id.strip.upcase }
  normalizes :description, with: ->(description) { description.strip }

  validates :name, presence: true, uniqueness: true,
    format: {with: NAME, message: "can only use letters, numbers, dashes and underscores"},
    exclusion: {in: %w[help], message: "is reserved for the help message"}
  validates :slack_channel_id, format: {with: Setting::CHANNEL_ID, message: "must be a Slack channel ID, like C01ABC23DEF"}
  validates :description, presence: true

  scope :ordered, -> { order(:name) }

  # @return [Hash] in the shape of SlackPairs::Configuration#channels
  def self.to_slack_pairs_channels
    ordered.to_h { |channel| [channel.name.to_sym, {channel_id: channel.slack_channel_id, description: channel.description}] }
  end
end
