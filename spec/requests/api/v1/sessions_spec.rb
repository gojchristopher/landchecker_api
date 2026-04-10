require "rails_helper"

RSpec.describe "Api::V1::Sessions", type: :request do
  describe "POST /api/v1/session" do
    it "creates a session for valid credentials" do
      user = User.create!(email: "user@example.com", password: "password123")
      post "/api/v1/session", params: { email: user.email, password: "password123" }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.dig("data", "user", "email")).to eq(user.email)
    end

    it "rejects invalid credentials" do
      User.create!(email: "user@example.com", password: "password123")
      post "/api/v1/session", params: { email: "user@example.com", password: "wrong-password" }
      expect(response).to have_http_status(:unauthorized)
    end
  end
end

