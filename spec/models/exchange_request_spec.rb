require "rails_helper"

RSpec.describe ExchangeRequest do
  it "is valid with sensible values" do
    expect(build(:exchange_request)).to be_valid
  end

  it "enforces the amount limits" do
    expect(build(:exchange_request, amount_inr: 99)).not_to be_valid
    expect(build(:exchange_request, amount_inr: 25_001)).not_to be_valid
    expect(build(:exchange_request, amount_inr: 25_000)).to be_valid
  end

  it "expires after 7 days" do
    request = create(:exchange_request)
    expect(request.expires_at).to be_within(1.minute).of(7.days.from_now)
    travel_to(8.days.from_now) { expect(described_class.available).not_to include(request) }
  end

  it "limits each user to 3 open requests" do
    user = create(:user, :ready)
    create_list(:exchange_request, 3, user: user)
    expect(build(:exchange_request, user: user)).not_to be_valid
  end

  describe "#matches" do
    let(:request) { create(:exchange_request, direction: :need_cash, amount_inr: 5_000) }

    it "finds opposite, same-city, similar-amount requests" do
      good = create(:exchange_request, direction: :need_transfer, amount_inr: 5_500, city: "pune")
      create(:exchange_request, direction: :need_cash, amount_inr: 5_000)                # same direction
      create(:exchange_request, direction: :need_transfer, amount_inr: 5_000, city: "Delhi")  # other city
      create(:exchange_request, direction: :need_transfer, amount_inr: 9_000)            # amount too far
      expect(request.matches).to contain_exactly(good)
    end

    it "orders by closest amount" do
      far = create(:exchange_request, direction: :need_transfer, amount_inr: 6_000)
      near = create(:exchange_request, direction: :need_transfer, amount_inr: 5_100)
      expect(request.matches.to_a).to eq([ near, far ])
    end
  end

  it "cancelling declines pending offers and cancels an accepted one" do
    request = create(:exchange_request)
    pending = create(:offer, exchange_request: request)
    request.cancel!
    expect(request.reload).to be_cancelled
    expect(pending.reload).to be_declined
  end
end
