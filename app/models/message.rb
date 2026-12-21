# A chat message between the two people of an accepted offer. Messages are never edited or deleted by users.
class Message < ApplicationRecord
  MAX_LENGTH = 1000

  belongs_to :offer
  belongs_to :sender, class_name: "User"

  validates :body, presence: true, length: { maximum: MAX_LENGTH }
  validate :sender_in_open_chat, on: :create

  scope :chronological, -> { order(:created_at, :id) }
  scope :unread_for, ->(user) { where(read_at: nil).where.not(sender_id: user.id) }

  after_create_commit :broadcast_to_chat

  def body=(value)
    super(value.to_s.strip)
  end

  private

  def sender_in_open_chat
    errors.add(:base, "Only the two people in this exchange can chat.") unless offer&.participant?(sender)
    errors.add(:base, "Chat is closed for this exchange.") unless offer&.chat_open?
  end

  def broadcast_to_chat
    broadcast_append_to offer, target: "messages_offer_#{offer_id}", partial: "messages/message", locals: { message: self }
  end
end
