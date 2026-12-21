# One person's offer to fulfil someone else's request ("I can help").
class Offer < ApplicationRecord
  MAX_PENDING_PER_USER = 5

  audited
  belongs_to :exchange_request
  belongs_to :responder, class_name: "User"
  has_many :messages, dependent: :destroy

  enum :status, { pending: 0, accepted: 1, declined: 2, withdrawn: 3, completed: 4, cancelled: 5 }

  validates :message, length: { maximum: 300 }
  validates :responder_id, uniqueness: { scope: :exchange_request_id, message: "already sent an offer for this request" }
  validate :can_be_offered, on: :create

  def requester
    exchange_request.user
  end

  # Messages can be sent only while the offer is accepted; afterwards the history stays readable.
  def chat_open?
    accepted?
  end

  def chat_readable?
    accepted? || completed? || cancelled? || withdrawn?
  end

  def participant?(user)
    user && [ requester.id, responder_id ].include?(user.id)
  end

  def other_party(user)
    user.id == responder_id ? requester : responder
  end

  def accept!
    transaction do
      exchange_request.lock!
      raise ActiveRecord::RecordInvalid, self unless pending? && exchange_request.available?

      exchange_request.offers.where(status: :pending).where.not(id: id).update_all(status: self.class.statuses[:declined])
      update!(status: :accepted)
      exchange_request.update!(status: :in_progress)
    end
  end

  def decline!
    update!(status: :declined)
  end

  # Responder withdraws. If it was already accepted the request becomes open again.
  def withdraw!
    transaction do
      was_accepted = accepted?
      update!(status: :withdrawn)
      exchange_request.update!(status: :open) if was_accepted
    end
  end

  # Each side states "it is done"; this is a user statement, not verified by the platform.
  def confirm_done!(user)
    transaction do
      user.id == responder_id ? update!(responder_done_at: Time.current) : update!(requester_done_at: Time.current)
      if requester_done_at && responder_done_at
        update!(status: :completed)
        exchange_request.update!(status: :completed)
      end
    end
  end

  # Phone numbers stay hidden until BOTH people have agreed to share.
  def phones_visible?
    requester_phone_shared_at.present? && responder_phone_shared_at.present?
  end

  def phone_shared_by?(user)
    user.id == responder_id ? responder_phone_shared_at.present? : requester_phone_shared_at.present?
  end

  def share_phone!(user)
    column = user.id == responder_id ? :responder_phone_shared_at : :requester_phone_shared_at
    update!(column => Time.current)
  end

  # Only possible while the other person has not shared yet (nothing has been revealed).
  def unshare_phone!(user)
    column = user.id == responder_id ? :responder_phone_shared_at : :requester_phone_shared_at
    update!(column => nil)
  end

  def done_by?(user)
    user.id == responder_id ? responder_done_at.present? : requester_done_at.present?
  end

  private

  def can_be_offered
    return errors.add(:base, "This request is not available any more.") unless exchange_request&.available?

    errors.add(:base, "You cannot send an offer to your own request.") if responder_id == exchange_request.user_id
    return unless responder && responder.sent_offers.pending.count >= MAX_PENDING_PER_USER

    errors.add(:base, "You have #{MAX_PENDING_PER_USER} offers waiting for an answer. Wait for replies or withdraw one.")
  end
end
