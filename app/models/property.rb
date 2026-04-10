class Property < ApplicationRecord
  PROPERTY_TYPES = %w[house apartment townhouse condo land].freeze
  STATUSES = %w[active pending sold].freeze

  has_many :watchlist_items, dependent: :destroy
  has_many :watchers, through: :watchlist_items, source: :user

  validates :title, presence: true
  validates :address, presence: true
  validates :price_cents, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :bedrooms, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :property_type, presence: true, inclusion: { in: PROPERTY_TYPES }
  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :latitude, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }, allow_nil: true
  validates :longitude, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }, allow_nil: true

  scope :with_coordinates, -> { where.not(latitude: nil, longitude: nil) }

  # Haversine distance in km (Earth radius 6371). Only rows with both coordinates.
  scope :within_radius_km, ->(lat, lng, km) {
    lat_f = lat.to_f
    lng_f = lng.to_f
    km_f = km.to_f
    return all.none if km_f <= 0
    with_coordinates.where(
      "6371 * acos(LEAST(1.0, GREATEST(-1.0, cos(radians(?)) * cos(radians(latitude)) * cos(radians(longitude) - radians(?)) + sin(radians(?)) * sin(radians(latitude))))) <= ?",
      lat_f, lng_f, lat_f, km_f
    )
  }

  scope :search_text, ->(query) {
    q = query.to_s.strip
    return all if q.blank?
    pattern = "%#{ActiveRecord::Base.sanitize_sql_like(q)}%"
    where("properties.title ILIKE :p OR properties.address ILIKE :p", p: pattern)
  }

  after_update_commit :broadcast_watched_update

  private

  def broadcast_watched_update
    hasPriceChanged = saved_change_to_price_cents?
    hasStatusChanged = saved_change_to_status?
    return unless hasPriceChanged || hasStatusChanged
    watchedUserIds = WatchlistItem.where(property_id: id).distinct.pluck(:user_id)
    return if watchedUserIds.empty?
    payload = {
      type: "property_updated",
      property: {
        id: id,
        title: title,
        address: address,
        price_cents: price_cents,
        bedrooms: bedrooms,
        property_type: property_type,
        status: status,
        latitude: latitude&.to_f,
        longitude: longitude&.to_f,
        updated_at: updated_at&.iso8601
      },
      changes: {
        price_cents: saved_change_to_price_cents,
        status: saved_change_to_status
      }
    }
    watchedUserIds.each do |userId|
      ActionCable.server.broadcast("watched_properties_user_#{userId}", payload)
    end
  end
end
