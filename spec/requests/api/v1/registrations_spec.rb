require "rails_helper"

RSpec.describe "Api::V1::Registrations", type: :request do
  describe "POST /api/v1/registrations" do
    it "creates a user, signs them in, and returns user payload" do
      expect do
        post "/api/v1/registrations",
          params: {
            email: "new@example.com",
            password: "password123",
            password_confirmation: "password123"
          },
          as: :json
      end.to change(User, :count).by(1)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json.dig("data", "user", "email")).to eq("new@example.com")
    end

    it "returns validation errors when email is taken" do
      User.create!(email: "taken@example.com", password: "password123")
      post "/api/v1/registrations",
        params: {
          email: "taken@example.com",
          password: "password123",
          password_confirmation: "password123"
        },
        as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns forbidden when already signed in" do
      existing = User.create!(email: "existing@example.com", password: "password123")
      post "/api/v1/session", params: { email: existing.email, password: "password123" }
      expect(response).to have_http_status(:ok)

      post "/api/v1/registrations",
        params: {
          email: "other@example.com",
          password: "password123",
          password_confirmation: "password123"
        },
        as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end
end
