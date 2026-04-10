class SavedSearch < ApplicationRecord
  ALLOWED_FILTER_KEYS = %w[
    min_price max_price bedrooms property_type q lat lng radius_km
    page per_page
  ].freeze

  belongs_to :user

  validates :name, presence: true, length: { maximum: 120 }
  validate :filters_must_be_hash_with_allowed_keys

  before_validation :normalize_filters

  def normalized_filters
    filters.is_a?(Hash) ? filters.stringify_keys.slice(*ALLOWED_FILTER_KEYS) : {}
  end

  private

  def normalize_filters
    self.filters = {} if filters.blank?
    return unless filters.is_a?(Hash)
    self.filters = filters.stringify_keys.slice(*ALLOWED_FILTER_KEYS)
  end

  def filters_must_be_hash_with_allowed_keys
    return if filters.is_a?(Hash)
    errors.add(:filters, "must be a hash")
  end
end
