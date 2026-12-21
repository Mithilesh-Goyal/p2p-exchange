class UserPolicy < ApplicationPolicy
  def index?
    user.admin? || user.moderator?
  end

  def update?
    return false if record == user # nobody changes their own status or role
    return false if record.admin? && !user.admin?

    user.admin? || (user.moderator? && record.member?)
  end
end
