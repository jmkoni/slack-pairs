require "rails_helper"

RSpec.describe User do
  let(:user) { User.create!(email: " Ada@Example.com ") }

  it "normalizes emails" do
    expect(user.email).to eq("ada@example.com")
    expect(User.find_by(email: "ADA@example.com ")).to eq(user)
  end

  it "requires a valid, unique email" do
    expect(User.new(email: "not an email")).not_to be_valid
    expect(User.new(email: user.email)).not_to be_valid
  end

  describe "sign-in tokens" do
    it "finds the user from a fresh token" do
      expect(User.find_by_token_for(:sign_in, user.generate_token_for(:sign_in))).to eq(user)
    end

    it "expire after 15 minutes" do
      token = user.generate_token_for(:sign_in)

      travel 16.minutes do
        expect(User.find_by_token_for(:sign_in, token)).to be_nil
      end
    end

    it "stop working once the user signs in" do
      token = user.generate_token_for(:sign_in)
      user.record_sign_in!

      expect(User.find_by_token_for(:sign_in, token)).to be_nil
    end
  end
end
