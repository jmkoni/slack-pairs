require "rails_helper"

RSpec.describe "Admin channels", type: :request do
  let(:user) { User.create!(email: "ada@example.com") }
  let!(:channel) { Channel.create!(name: "bipoc", slack_channel_id: "C01SYB3QMNW", description: "for anyone who identifies as BIPOC") }

  it "requires signing in" do
    get admin_channels_path

    expect(response).to redirect_to(new_session_path)
  end

  context "when signed in" do
    before { sign_in_as(user) }

    it "lists channels" do
      get admin_channels_path

      expect(response.body).to include("bipoc", "C01SYB3QMNW")
    end

    it "adds a channel" do
      post admin_channels_path, params: {channel: {name: "Wakanda", slack_channel_id: "C01SYCRDFCJ", description: "for Black APers"}}

      expect(response).to redirect_to(admin_channels_path)
      expect(Channel.find_by(name: "wakanda")).to have_attributes(slack_channel_id: "C01SYCRDFCJ")
    end

    it "shows errors for an invalid channel" do
      post admin_channels_path, params: {channel: {name: "help", slack_channel_id: "nope", description: ""}}

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("is reserved for the help message")
    end

    it "updates a channel" do
      patch admin_channel_path(channel), params: {channel: {description: "for BIPOC APers"}}

      expect(response).to redirect_to(admin_channels_path)
      expect(channel.reload.description).to eq("for BIPOC APers")
    end

    it "removes a channel" do
      delete admin_channel_path(channel)

      expect(response).to redirect_to(admin_channels_path)
      expect(Channel.exists?(channel.id)).to be(false)
    end
  end
end
