class OfferPolicy < ApplicationPolicy
  def create? = user.ready_to_transact? && record.exchange_request.user_id != user.id
  def accept? = requester? && record.pending?
  def decline? = accept?
  def withdraw? = record.responder_id == user.id && (record.pending? || record.accepted?)
  def complete? = record.participant?(user) && record.accepted? && !record.done_by?(user)

  def chat? = record.participant?(user) && (record.chat_open? || (record.chat_readable? && record.messages.exists?))
  def send_message? = record.participant?(user) && record.chat_open?

  def share_phone? = record.participant?(user) && record.accepted? && !record.phone_shared_by?(user)
  def unshare_phone? = record.participant?(user) && record.accepted? && record.phone_shared_by?(user) && !record.phones_visible?

  private

  def requester? = record.exchange_request.user_id == user.id
end
