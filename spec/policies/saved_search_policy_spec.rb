require "rails_helper"

RSpec.describe SavedSearchPolicy, type: :policy do
  subject(:policy) { described_class }

  let(:user) { User.create!(email: "owner@example.com", password: "password123") }
  let(:other) { User.create!(email: "other@example.com", password: "password123") }
  let(:saved_search) { SavedSearch.create!(user: user, name: "Test", filters: {}) }

  permissions :show?, :update?, :destroy? do
    it "denies access when not owner" do
      expect(policy).not_to permit(other, saved_search)
    end

    it "grants access to owner" do
      expect(policy).to permit(user, saved_search)
    end
  end
end
