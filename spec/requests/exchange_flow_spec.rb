require "rails_helper"

RSpec.describe "Exchange requests and offers" do
  let(:poster) { create(:user, :ready) }
  let(:helper_user) { create(:user, :ready) }
  let(:valid_params) { { exchange_request: { direction: "need_cash", amount_inr: 3000, city: "Pune", area: "Kothrud", note: "Evening" } } }

  it "sends users with an incomplete profile to finish it first" do
    sign_in create(:user)
    get new_exchange_request_path
    expect(response).to redirect_to(edit_profile_path)
  end

  it "lets a ready user post a request" do
    sign_in poster
    expect { post exchange_requests_path, params: valid_params }.to change(ExchangeRequest, :count).by(1)
    expect(response).to redirect_to(ExchangeRequest.last)
  end

  it "rejects an amount over the cap" do
    sign_in poster
    post exchange_requests_path, params: { exchange_request: valid_params[:exchange_request].merge(amount_inr: 50_000) }
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "shows others' requests in the feed without contact details, and hides your own" do
    mine = create(:exchange_request, user: poster)
    theirs = create(:exchange_request, user: helper_user, city: "Pune")
    sign_in poster
    get exchange_requests_path
    expect(response.body).to include(exchange_request_path(theirs))
    expect(response.body).not_to include(exchange_request_path(mine))
    expect(response.body).not_to include(helper_user.phone, helper_user.email)
  end

  it "filters the feed by city" do
    create(:exchange_request, user: helper_user, city: "Delhi")
    sign_in poster
    get exchange_requests_path, params: { city: "pune" }
    expect(response.body).not_to include("Delhi")
  end

  describe "sending and answering an offer" do
    let!(:request) { create(:exchange_request, user: poster) }

    it "keeps phone numbers hidden after accepting, until both people share" do
      sign_in helper_user
      post exchange_request_offers_path(request), params: { offer: { message: "Hi" } }
      offer = Offer.last
      sign_out helper_user

      sign_in poster
      patch accept_offer_path(offer)
      get offers_path
      expect(response.body).not_to include(helper_user.phone)
      patch share_phone_offer_path(offer)
      get offers_path
      expect(response.body).not_to include(helper_user.phone) # only one side has agreed
      sign_out poster

      sign_in helper_user
      get offers_path
      expect(response.body).not_to include(poster.phone) # the poster agreed, but I have not
      patch share_phone_offer_path(offer)
      get offers_path
      expect(response.body).to include(poster.phone)
      sign_out helper_user

      sign_in poster
      get offers_path
      expect(response.body).to include(helper_user.phone)
    end

    it "blocks someone else from accepting" do
      offer = create(:offer, exchange_request: request)
      sign_in create(:user, :ready)
      patch accept_offer_path(offer)
      expect(offer.reload).to be_pending
    end

    it "blocks the poster from offering on their own request" do
      sign_in poster
      expect { post exchange_request_offers_path(request), params: { offer: { message: "x" } } }.not_to change(Offer, :count)
    end

    it "lets the poster decline" do
      offer = create(:offer, exchange_request: request)
      sign_in poster
      patch decline_offer_path(offer)
      expect(offer.reload).to be_declined
    end

    it "lets only the owner cancel the request" do
      sign_in helper_user
      patch cancel_exchange_request_path(request)
      expect(request.reload).to be_open
      sign_out helper_user
      sign_in poster
      patch cancel_exchange_request_path(request)
      expect(request.reload).to be_cancelled
    end

    it "locks editing once an offer exists" do
      create(:offer, exchange_request: request)
      sign_in poster
      patch exchange_request_path(request), params: { exchange_request: { amount_inr: 100 } }
      expect(request.reload.amount_inr).to eq(5_000)
    end
  end
end
