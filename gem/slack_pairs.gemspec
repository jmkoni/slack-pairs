require_relative "lib/slack_pairs/version"

Gem::Specification.new do |spec|
  spec.name = "slack_pairs"
  spec.version = SlackPairs::VERSION
  spec.authors = ["Jennifer Konikowski"]
  spec.email = ["jmkoni@icloud.com"]

  spec.summary = "Pairs and groups Slack channel members for coffee chats, with a small moderator bot."
  spec.description = "A self-hosted Donut alternative: shuffles a Slack channel's members into balanced pairs or groups " \
    "and opens a group DM for each. Also handles /mods and /add-to-channel slash commands."
  spec.homepage = "https://github.com/jmkoni/slack-pairs"
  spec.license = "GPL-3.0-only"
  spec.required_ruby_version = ">= 3.3"

  spec.metadata["source_code_uri"] = "https://github.com/jmkoni/slack-pairs/tree/main/gem"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*.rb", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "logger"
  spec.add_dependency "slack-ruby-client", ">= 2.0"
end
