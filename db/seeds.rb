# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

User.find_or_create_by!(email: "demo@landchecker.test") do |user|
  user.password = "password123"
  user.password_confirmation = "password123"
end

Property.find_or_create_by!(title: "Modern Apartment", address: "101 Market St, San Francisco, CA") do |property|
  property.price_cents = 525_000_00
  property.bedrooms = 2
  property.property_type = "apartment"
  property.status = "active"
  property.latitude = 37.793_6
  property.longitude = -122.396_6
end

Property.find_or_create_by!(title: "Family House", address: "22 Oak Avenue, Oakland, CA") do |property|
  property.price_cents = 850_000_00
  property.bedrooms = 4
  property.property_type = "house"
  property.status = "active"
  property.latitude = 37.804_4
  property.longitude = -122.271_2
end

Property.find_or_create_by!(title: "Townhouse Close to Transit", address: "8 Cedar Lane, Berkeley, CA") do |property|
  property.price_cents = 675_000_00
  property.bedrooms = 3
  property.property_type = "townhouse"
  property.status = "active"
  property.latitude = 37.871_6
  property.longitude = -122.272_8
end
