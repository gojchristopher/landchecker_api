require "rails_helper"

RSpec.describe "Api::V1::Properties", type: :request do
  def sign_in_as(user)
    post "/api/v1/session", params: { email: user.email, password: "password123" }
    expect(response).to have_http_status(:ok)
  end

  describe "GET /api/v1/properties" do
    it "supports filtering by price range, bedrooms, and property type" do
      Property.create!(title: "A", address: "1 A St", price_cents: 300_000_00, bedrooms: 2, property_type: "house", status: "active")
      Property.create!(title: "B", address: "2 B St", price_cents: 700_000_00, bedrooms: 4, property_type: "house", status: "active")
      Property.create!(title: "C", address: "3 C St", price_cents: 500_000_00, bedrooms: 2, property_type: "apartment", status: "active")

      get "/api/v1/properties", params: { min_price: "250000", max_price: "600000", bedrooms: "2", property_type: "apartment" }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      titles = json.fetch("data").map { |property| property.fetch("title") }
      expect(titles).to contain_exactly("C")
    end

    it "filters by text query on title or address" do
      Property.create!(title: "Sunset Villa", address: "1 A St", price_cents: 400_000_00, bedrooms: 2, property_type: "house", status: "active")
      Property.create!(title: "Other", address: "99 Market St", price_cents: 400_000_00, bedrooms: 2, property_type: "house", status: "active")

      get "/api/v1/properties", params: { q: "market" }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      titles = json.fetch("data").map { |p| p.fetch("title") }
      expect(titles).to contain_exactly("Other")
    end

    it "filters by radius around a point (km)" do
      Property.create!(title: "Near", address: "Near", price_cents: 300_000_00, bedrooms: 2, property_type: "house", status: "active", latitude: 37.77, longitude: -122.42)
      Property.create!(title: "Far", address: "Far", price_cents: 300_000_00, bedrooms: 2, property_type: "house", status: "active", latitude: 40.0, longitude: -74.0)

      get "/api/v1/properties", params: { lat: "37.7749", lng: "-122.4194", radius_km: "50" }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      titles = json.fetch("data").map { |p| p.fetch("title") }
      expect(titles).to contain_exactly("Near")
    end

    it "lists watchlisted properties first when signed in" do
      user = User.create!(email: "sort@example.com", password: "password123")
      older = Property.create!(title: "Older", address: "1 Old St", price_cents: 300_000_00, bedrooms: 2, property_type: "house", status: "active")
      newer = Property.create!(title: "Newer", address: "2 New St", price_cents: 300_000_00, bedrooms: 2, property_type: "house", status: "active")

      get "/api/v1/properties"
      expect(response).to have_http_status(:ok)
      guest_titles = JSON.parse(response.body).fetch("data").map { |p| p.fetch("title") }
      expect(guest_titles).to eq(%w[Newer Older])

      sign_in_as(user)
      post "/api/v1/watchlist", params: { property_id: older.id }
      expect(response).to have_http_status(:created)

      get "/api/v1/properties"
      expect(response).to have_http_status(:ok)
      signed_in_titles = JSON.parse(response.body).fetch("data").map { |p| p.fetch("title") }
      expect(signed_in_titles).to eq(%w[Older Newer])
    end
  end
end
