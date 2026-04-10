class User < ApplicationRecord
  has_secure_password

  has_many :watchlist_items, dependent: :destroy
  has_many :watched_properties, through: :watchlist_items, source: :property
  has_many :saved_searches, dependent: :destroy

  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, if: :password_digest_changed?
  validates :password_confirmation, presence: true, on: :create

  before_validation :normalize_email

  private

  def normalize_email
    return if email.blank?
    self.email = email.strip.downcase
  end
end

