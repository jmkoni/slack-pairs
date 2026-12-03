require "rails_helper"

RSpec.describe "Signing in", type: :request do
  let!(:user) { User.create!(email: "ada@example.com") }
  let(:client) { stub_slack_client }
  let(:notice) { "If that email belongs to an admin, we've sent a sign-in link to their Slack DMs." }

  describe "requesting a link" do
    it "DMs an admin a sign-in link" do
      allow(client).to receive(:user_id_for_email).with("ada@example.com").and_return("U1")
      sent = nil
      allow(client).to receive(:private_message) { |_user_id, text:| sent = text }

      post session_path, params: {email: " ADA@example.com "}

      expect(response).to redirect_to(new_session_path)
      expect(flash[:notice]).to eq(notice)
      expect(sent).to match(%r{http://www\.example\.com/sign_in\?token=\S+})
    end

    it "responds the same way for an unknown email, without contacting Slack" do
      expect(SlackPairs::Client).not_to receive(:new)

      post session_path, params: {email: "nobody@example.com"}

      expect(response).to redirect_to(new_session_path)
      expect(flash[:notice]).to eq(notice)
    end

    it "still responds normally if Slack fails" do
      allow(client).to receive(:user_id_for_email).and_raise(Slack::Web::Api::Errors::MissingScope.new("missing_scope"))

      post session_path, params: {email: "ada@example.com"}

      expect(flash[:notice]).to eq(notice)
    end
  end

  describe "using the link" do
    let(:token) { user.generate_token_for(:sign_in) }

    it "asks for confirmation instead of signing in straight away" do
      get magic_link_path(token: token)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(token)
      expect(user.reload.last_signed_in_at).to be_nil
    end

    it "signs in once confirmed" do
      post magic_link_path, params: {token: token}

      expect(response).to redirect_to(admin_root_path)
      expect(user.reload.last_signed_in_at).to be_present
      get admin_settings_path
      expect(response).to have_http_status(:ok)
    end

    it "works only once" do
      post magic_link_path, params: {token: token}
      delete session_path
      post magic_link_path, params: {token: token}

      expect(response).to redirect_to(new_session_path)
      expect(flash[:alert]).to eq("That sign-in link is invalid, expired, or already used.")
    end

    it "rejects a made-up token" do
      post magic_link_path, params: {token: "nope"}

      expect(response).to redirect_to(new_session_path)
    end
  end

  it "signs out" do
    sign_in_as(user)
    delete session_path

    get admin_settings_path
    expect(response).to redirect_to(new_session_path)
  end
end
