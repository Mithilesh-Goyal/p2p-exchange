# A user's need: either cash, or money in their bank account (online transfer).
# The platform only introduces people; no money moves through it.
class ExchangeRequest < ApplicationRecord
  MIN_AMOUNT_INR = 100
  MAX_AMOUNT_INR = 25_000 # keep well below the Rs 2 lakh cash limit; see docs/LEGAL.md
  EXPIRY = 7.days
  MAX_OPEN_PER_USER = 3
  MATCH_TOLERANCE = 0.25

  audited
  belongs_to :user
  has_many :offers, dependent: :destroy

  enum :direction, { need_cash: 0, need_transfer: 1 }
  enum :status, { open: 0, in_progress: 1, completed: 2, cancelled: 3, expired: 4 }

  attribute :expires_at, default: -> { EXPIRY.from_now }

  validates :amount_inr, numericality: { only_integer: true, greater_than_or_equal_to: MIN_AMOUNT_INR, less_than_or_equal_to: MAX_AMOUNT_INR }
  validates :city, presence: true, length: { maximum: 80 }
  validates :area, length: { maximum: 80 }
  validates :note, length: { maximum: 300 }
  validate :open_request_limit, on: :create

  scope :available, -> { open.where("expires_at > ?", Time.current) }
  scope :in_city, ->(city) { where("lower(city) = ?", city.to_s.strip.downcase) }

  def opposite_direction
    need_cash? ? "need_transfer" : "need_cash"
  end

  # Who gives what, in plain words.
  def description
    need_cash? ? "Needs cash, will send an online transfer" : "Needs an online transfer, will give cash"
  end

  def available?
    open? && expires_at > Time.current
  end

  def editable?
    open? && offers.none?
  end

  def accepted_offer
    offers.find_by(status: %i[accepted completed])
  end

  # Open requests nearby with the opposite need and a similar amount, closest amount first.
  def matches
    low = (amount_inr * (1 - MATCH_TOLERANCE)).ceil
    high = (amount_inr * (1 + MATCH_TOLERANCE)).floor
    self.class.available.in_city(city).where(direction: opposite_direction, amount_inr: low..high)
        .where.not(user_id: user_id)
        .order(Arel.sql(ActiveRecord::Base.sanitize_sql_array([ "abs(amount_inr - ?)", amount_inr ])))
  end

  def cancel!
    transaction do
      offers.where(status: %i[pending accepted]).find_each { |o| o.update!(status: o.accepted? ? :cancelled : :declined) }
      update!(status: :cancelled)
    end
  end

  private

  def open_request_limit
    return unless user && user.exchange_requests.available.count >= MAX_OPEN_PER_USER

    errors.add(:base, "You can have at most #{MAX_OPEN_PER_USER} open requests. Cancel one first.")
  end
end
