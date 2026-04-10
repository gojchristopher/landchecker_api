class WatchlistItem < ApplicationRecord
  belongs_to :user
  belongs_to :property

  validates :user_id, presence: true
  validates :property_id, presence: true
  validates :property_id, uniqueness: { scope: :user_id }
end

