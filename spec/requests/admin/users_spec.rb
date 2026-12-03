require "rails_helper"

RSpec.describe "Admin users", type: :request do
  let(:user) { User.create!(email: "ada@example.com") }

  it "requires signing in" do
    get admin_users_path

    expect(response).to redirect_to(new_session_path)
  end

  context "when signed in" do
    before { sign_in_as(user) }

    it "lists admins" do
      get admin_users_path

      expect(response.body).to include("ada@example.com")
    end

    it "adds an admin" do
      post admin_users_path, params: {user: {email: "grace@example.com"}}

      expect(response).to redirect_to(admin_users_path)
      expect(User.exists?(email: "grace@example.com")).to be(true)
    end

    it "shows errors for an invalid email" do
      post admin_users_path, params: {user: {email: "ada@example.com"}}

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Email has already been taken")
    end

    it "removes another admin" do
      other = User.create!(email: "grace@example.com")

      delete admin_user_path(other)

      expect(User.exists?(other.id)).to be(false)
    end

    it "won't let an admin remove themselves" do
      delete admin_user_path(user)

      expect(flash[:alert]).to eq("You can't remove yourself.")
      expect(User.exists?(user.id)).to be(true)
    end
  end
end
