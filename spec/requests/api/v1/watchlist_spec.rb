require "rails_helper"

RSpec.describe "Api::V1::Watchlist", type: :request do
  def sign_in_as(user)
    post "/api/v1/session", params: { email: user.email, password: "password123" }
    expect(response).to have_http_status(:ok)
  end

  describe "POST /api/v1/watchlist" do
    it "adds a property to the user's watchlist" do
      user = User.create!(email: "user@example.com", password: "password123")
      property = Property.create!(title: "A", address: "1 A St", price_cents: 300_000_00, bedrooms: 2, property_type: "house", status: "active")

      sign_in_as(user)

      post "/api/v1/watchlist", params: { property_id: property.id }
      expect(response).to have_http_status(:created)
      expect(user.watched_properties.reload.pluck(:id)).to contain_exactly(property.id)
    end
  end

  describe "DELETE /api/v1/watchlist/:property_id" do
    it "removes a property from the user's watchlist" do
      user = User.create!(email: "user@example.com", password: "password123")
      property = Property.create!(title: "A", address: "1 A St", price_cents: 300_000_00, bedrooms: 2, property_type: "house", status: "active")
      WatchlistItem.create!(user: user, property: property)

      sign_in_as(user)

      delete "/api/v1/watchlist/#{property.id}"
      expect(response).to have_http_status(:no_content)
      expect(user.watched_properties.reload).to be_empty
    end
  end
end

