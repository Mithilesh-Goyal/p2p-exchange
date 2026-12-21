require "rails_helper"

RSpec.describe Message do
  let(:offer) { create(:offer).tap(&:accept!) }

  it "lets both participants write while the offer is accepted" do
    expect(build(:message, offer: offer, sender: offer.responder)).to be_valid
    expect(build(:message, offer: offer, sender: offer.requester)).to be_valid
  end

  it "rejects outsiders" do
    expect(build(:message, offer: offer, sender: create(:user, :ready))).not_to be_valid
  end

  it "rejects messages before acceptance" do
    pending_offer = create(:offer)
    expect(build(:message, offer: pending_offer, sender: pending_offer.responder)).not_to be_valid
  end

  it "rejects messages after completion" do
    offer.confirm_done!(offer.requester)
    offer.confirm_done!(offer.responder)
    expect(build(:message, offer: offer.reload, sender: offer.responder)).not_to be_valid
  end

  it "rejects blank and over-long bodies" do
    expect(build(:message, offer: offer, body: "   ")).not_to be_valid
    expect(build(:message, offer: offer, body: "x" * 1001)).not_to be_valid
  end

  it "broadcasts new messages to the offer's chat stream" do
    expect { create(:message, offer: offer) }
      .to have_broadcasted_to(offer.to_gid_param)
  end
end
