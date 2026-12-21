class AdminDashboardPolicy < ApplicationPolicy
  def show?
    user&.admin? || user&.moderator?
  end
end
