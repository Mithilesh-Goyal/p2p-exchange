require "rails_helper"

RSpec.describe Offer do
  let(:request) { create(:exchange_request) }

  it "cannot be sent to your own request" do
    expect(build(:offer, exchange_request: request, responder: request.user)).not_to be_valid
  end

  it "allows one offer per person per request" do
    offer = create(:offer, exchange_request: request)
    expect(build(:offer, exchange_request: request, responder: offer.responder)).not_to be_valid
  end

  it "cannot be sent to a closed request" do
    request.update!(status: :cancelled)
    expect(build(:offer, exchange_request: request)).not_to be_valid
  end

  it "limits pending offers per person to 5" do
    responder = create(:user, :ready)
    create_list(:offer, 5, responder: responder)
    expect(build(:offer, responder: responder)).not_to be_valid
  end

  describe "#accept!" do
    it "accepts one offer, declines the others and moves the request on" do
      a = create(:offer, exchange_request: request)
      b = create(:offer, exchange_request: request)
      a.accept!
      expect([ a.reload.status, b.reload.status, request.reload.status ]).to eq(%w[accepted declined in_progress])
    end

    it "refuses a second acceptance" do
      a = create(:offer, exchange_request: request)
      b = create(:offer, exchange_request: request)
      a.accept!
      expect { b.accept! }.to raise_error(ActiveRecord::RecordInvalid)
    end
  end

  it "reopens the request when an accepted offer is withdrawn" do
    offer = create(:offer, exchange_request: request)
    offer.accept!
    offer.withdraw!
    expect(request.reload).to be_open
  end

  it "completes only when both sides confirm" do
    offer = create(:offer, exchange_request: request)
    offer.accept!
    offer.confirm_done!(request.user)
    expect(offer.reload).to be_accepted
    offer.confirm_done!(offer.responder)
    expect([ offer.reload.status, request.reload.status ]).to eq(%w[completed completed])
  end

  describe "phone sharing" do
    let(:offer) { create(:offer, exchange_request: request).tap(&:accept!) }

    it "is hidden until both people share" do
      expect(offer.phones_visible?).to be(false)
      offer.share_phone!(request.user)
      expect(offer.phones_visible?).to be(false)
      offer.share_phone!(offer.responder)
      expect(offer.phones_visible?).to be(true)
    end

    it "can be taken back only before the other person shares" do
      offer.share_phone!(request.user)
      expect(OfferPolicy.new(request.user, offer).unshare_phone?).to be(true)
      offer.share_phone!(offer.responder)
      expect(OfferPolicy.new(request.user, offer).unshare_phone?).to be(false)
    end

    it "is not offered to outsiders or before acceptance" do
      expect(OfferPolicy.new(create(:user, :ready), offer).share_phone?).to be(false)
      pending_offer = create(:offer)
      expect(OfferPolicy.new(pending_offer.responder, pending_offer).share_phone?).to be(false)
    end
  end
end
