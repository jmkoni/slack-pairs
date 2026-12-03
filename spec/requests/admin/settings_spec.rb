require "rails_helper"

RSpec.describe "Admin settings", type: :request do
  let(:user) { User.create!(email: "ada@example.com") }

  it "requires signing in" do
    get admin_settings_path

    expect(response).to redirect_to(new_session_path)
  end

  context "when signed in" do
    before { sign_in_as(user) }

    it "shows the current settings" do
      Setting.current.update!(contact_name: "Jennifer")

      get admin_settings_path

      expect(response.body).to include("Jennifer", "Pair introduction")
    end

    it "saves changes" do
      patch admin_settings_path, params: {setting: {
        pairing_channel: "c0pairs", pair_size: "3", group_size: "5",
        pair_message: "Hi {mentions}!", contact_name: "the mods", ignored_user_ids_text: "U0BOT\nU0OTHER"
      }}

      expect(response).to redirect_to(admin_settings_path)
      expect(Setting.current).to have_attributes(
        pairing_channel: "C0PAIRS", pair_size: 3, group_size: 5, pair_message: "Hi {mentions}!",
        contact_name: "the mods", ignored_user_ids: ["U0BOT", "U0OTHER"]
      )
    end

    it "shows errors without saving invalid settings" do
      patch admin_settings_path, params: {setting: {pair_size: "12", contact_name: ""}}

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Pair size must be between 2 and 7", "Contact name can&#39;t be blank")
      expect(Setting.current.contact_name).to eq("an admin")
    end
  end
end
