require "rails_helper"

RSpec.describe "Api::V1::SavedSearches", type: :request do
  def sign_in_as(user)
    post "/api/v1/session", params: { email: user.email, password: "password123" }
    expect(response).to have_http_status(:ok)
  end

  describe "GET /api/v1/saved_searches" do
    it "returns the current user's saved searches" do
      user = User.create!(email: "user@example.com", password: "password123")
      SavedSearch.create!(user: user, name: "Oakland", filters: { "max_price" => "600000", "property_type" => "house" })
      sign_in_as(user)

      get "/api/v1/saved_searches"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      names = json.fetch("data").map { |row| row.fetch("name") }
      expect(names).to include("Oakland")
    end
  end

  describe "POST /api/v1/saved_searches" do
    it "creates a saved search with allowed filter keys only" do
      user = User.create!(email: "user@example.com", password: "password123")
      sign_in_as(user)

      post "/api/v1/saved_searches",
        params: {
          name: "SF radius",
          filters: {
            min_price: "400000",
            lat: "37.77",
            lng: "-122.42",
            radius_km: "25",
            evil: "nope"
          }
        },
        as: :json

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json.dig("data", "name")).to eq("SF radius")
      expect(json.dig("data", "filters").keys).not_to include("evil")
      expect(json.dig("data", "filters", "lat")).to eq("37.77")
    end
  end
end
