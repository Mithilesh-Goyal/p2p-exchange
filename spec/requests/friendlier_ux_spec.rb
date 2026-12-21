require "rails_helper"

RSpec.describe "Friendlier screens" do
  let(:member) { create(:user, :ready) }

  before { sign_in member }

  describe "home" do
    it "offers the three things people usually come to do" do
      get root_path
      expect(response.body).to include("I need cash", "I need money in my bank", "I can help someone")
      expect(response.body).to include(new_exchange_request_path(direction: "need_cash"))
    end

    it "asks people without a finished profile to complete it, and hides the actions" do
      sign_in create(:user)
      get root_path
      expect(response.body).to include("Almost there!")
      expect(response.body).not_to include("I need money in my bank")
    end
  end

  describe "Nearby" do
    it "starts with the member's own city and says so" do
      create(:exchange_request, city: "Pune")
      create(:exchange_request, city: "Delhi")
      get exchange_requests_path
      expect(response.body).to include("Showing posts in Pune.", "Show all cities")
      expect(response.body).not_to include("Delhi")
    end

    it "shows every city once the member asks for them all" do
      create(:exchange_request, city: "Delhi")
      get exchange_requests_path(city: "")
      expect(response.body).to include("Delhi")
      expect(response.body).not_to include("Showing posts in")
    end
  end

  describe "posting" do
    it "preselects what the member said they need" do
      get new_exchange_request_path(direction: "need_transfer")
      expect(response.body).to match(/<input[^>]*value="need_transfer"[^>]*checked/)
    end

    it "ignores a direction it does not know" do
      get new_exchange_request_path(direction: "bogus")
      expect(response).to have_http_status(:ok)
    end

    it "offers quick amounts" do
      get new_exchange_request_path
      expect(response.body).to include("₹500", "₹10,000")
    end
  end

  describe "a request, from a helper's side" do
    it "spells out who hands over what" do
      get exchange_request_path(create(:exchange_request, direction: :need_cash, amount_inr: 2000))
      expect(response.body).to include("What this means for you", "You hand over ₹2,000 in cash. They pay you ₹2,000 online.")
    end

    it "explains the opposite case too" do
      get exchange_request_path(create(:exchange_request, direction: :need_transfer, amount_inr: 2000))
      expect(response.body).to include("They hand over ₹2,000 in cash. You pay them ₹2,000 online.")
    end

    it "does not explain the exchange to the person who posted it" do
      get exchange_request_path(create(:exchange_request, user: member))
      expect(response.body).not_to include("What this means for you")
    end
  end

  describe "Replies" do
    it "puts replies that need an answer first and counts them in the menu" do
      mine = create(:exchange_request, user: member)
      create(:offer, exchange_request: mine, message: "Free after six")
      get offers_path
      expect(response.body).to include("Needs your answer", "Free after six")
      expect(response.body).to match(/class="nav-badge"[^>]*>1</)
    end

    it "shows no badge when nothing is waiting" do
      get root_path
      expect(response.body).not_to include('class="nav-badge"')
    end

    it "counts unread chat messages too" do
      offer = create(:offer).tap(&:accept!)
      create(:message, offer: offer, sender: offer.responder)
      sign_in offer.requester
      get root_path
      expect(response.body).to match(/class="nav-badge"[^>]*>1</)
    end
  end

  it "titles each page for the browser tab" do
    get exchange_requests_path
    expect(response.body).to include("<title>Who needs what nearby · P2P Exchange</title>")
  end

  it "shows the two-step status when it is switched on" do
    member.enable_otp!(User.new_otp_secret)
    get two_factor_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("On")
  end
end
