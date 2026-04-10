class UserPolicy < ApplicationPolicy
  def show?
    user.present? && record.id == user.id
  end

  def create?
    user.blank?
  end
end
