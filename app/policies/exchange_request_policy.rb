class ExchangeRequestPolicy < ApplicationPolicy
  def create? = user.ready_to_transact?
  def update? = owner? && record.editable?
  def cancel? = owner? && (record.open? || record.in_progress?)

  private

  def owner? = record.user_id == user.id
end
