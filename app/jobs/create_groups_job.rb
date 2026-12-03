# Pairs and groups channel members on the first Monday of the month. See SlackPairs::Matchmaker.
class CreateGroupsJob < ApplicationJob
  def self.perform
    SlackPairs::Matchmaker.new.run
  end
end
