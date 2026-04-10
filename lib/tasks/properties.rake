# frozen_string_literal: true

namespace :properties do
  desc "Create N random properties with type-appropriate attributes (default 100). Example: bin/rails \"properties:seed_random[100]\""
  task :seed_random, [ :count ] => :environment do |_t, args|
    count = args[:count].to_i
    count = 100 if count <= 0
    rng = Random.new
    type_specs = {
      "house" => { bedroom_range: (2..5), price_range: 400_000_00..2_000_000_00, title_prefix: "House" },
      "apartment" => { bedroom_range: (0..3), price_range: 280_000_00..1_100_000_00, title_prefix: "Apartment" },
      "townhouse" => { bedroom_range: (2..4), price_range: 450_000_00..1_400_000_00, title_prefix: "Townhouse" },
      "condo" => { bedroom_range: (1..3), price_range: 350_000_00..1_250_000_00, title_prefix: "Condo" },
      "land" => { bedroom_range: (0..0), price_range: 75_000_00..4_500_000_00, title_prefix: "Land parcel" }
    }.freeze
    streets = %w[Oak Maple Pine Cedar Birch Willow Market Mission Valencia].freeze
    cities = [
      [ "San Francisco", "CA", 37.75, 37.78, -122.48, -122.38 ],
      [ "Oakland", "CA", 37.78, 37.84, -122.32, -122.20 ],
      [ "Berkeley", "CA", 37.85, 37.90, -122.32, -122.24 ],
      [ "San Jose", "CA", 37.30, 37.38, -122.05, -121.85 ]
    ].freeze
    count.times do
      property_type = Property::PROPERTY_TYPES.sample(random: rng)
      spec = type_specs.fetch(property_type)
      city, st, lat_lo, lat_hi, lng_lo, lng_hi = cities.sample(random: rng)
      Property.create!(
        title: "#{spec[:title_prefix]} #{SecureRandom.alphanumeric(10)}",
        address: "#{rng.rand(1..9999)} #{streets.sample(random: rng)} #{[ 'St', 'Ave', 'Dr', 'Ln' ].sample(random: rng)}, #{city}, #{st}",
        price_cents: rng.rand(spec[:price_range]),
        bedrooms: rng.rand(spec[:bedroom_range]),
        property_type: property_type,
        status: Property::STATUSES.sample(random: rng),
        latitude: lat_lo + rng.rand * (lat_hi - lat_lo),
        longitude: lng_lo + rng.rand * (lng_hi - lng_lo)
      )
    end
    puts "Created #{count} random properties."
  end
end
