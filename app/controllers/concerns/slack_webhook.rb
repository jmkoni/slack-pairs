# For controllers receiving Slack slash commands: rejects requests without a valid Slack signature.
module SlackWebhook
  extend ActiveSupport::Concern

  SIGNATURE_ERRORS = [
    Slack::Events::Request::InvalidSignature,
    Slack::Events::Request::TimestampExpired,
    Slack::Events::Request::MissingSigningSecret
  ].freeze

  included do
    skip_forgery_protection
    before_action :verify_slack_signature
  end

  private

  def verify_slack_signature
    Slack::Events::Request.new(request).verify!
  rescue *SIGNATURE_ERRORS => e
    Rails.logger.warn("Rejected Slack webhook: #{e.class.name.demodulize}")
    head :forbidden
  end
end
