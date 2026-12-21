require "rails_helper"

RSpec.describe "Language choice" do
  it "shows English by default" do
    get root_path
    expect(response.body).to include('<html lang="en">', "Swap cash for online payments with people near you")
  end

  it "remembers a Hindi choice and returns to the same page" do
    get locale_path(:hi), headers: { "HTTP_REFERER" => about_url }
    expect(response).to redirect_to(about_url)

    follow_redirect!
    expect(response.body).to include('<html lang="hi">', "अपने आसपास के लोगों से कैश और ऑनलाइन पेमेंट की अदला-बदली करें")
    expect(response.body).to include("English") # the switch now offers the other language
  end

  it "can switch back to English" do
    get locale_path(:hi)
    get locale_path(:en)
    get root_path
    expect(response.body).to include('<html lang="en">')
  end

  it "ignores a language the app does not have" do
    get "/locale/fr"
    expect(response).to have_http_status(:not_found)
  end

  it "starts in Hindi when the browser asks for Hindi" do
    get root_path, headers: { "Accept-Language" => "hi-IN,hi;q=0.9,en;q=0.8" }
    expect(response.body).to include('<html lang="hi">')
  end

  it "lets a saved choice win over the browser language" do
    get locale_path(:en)
    get root_path, headers: { "Accept-Language" => "hi" }
    expect(response.body).to include('<html lang="en">')
  end

  def about_url = "http://www.example.com/"

  describe "every signed-in page in Hindi" do
    let(:user) { create(:user, :ready) }
    let(:offer) { create(:offer).tap(&:accept!) }
    let(:request_record) { create(:exchange_request) }

    before do
      get locale_path(:hi)
    end

    it "renders requests, offers, chat, profile and security without missing text" do
      sign_in offer.responder
      [ exchange_requests_path, mine_exchange_requests_path, new_exchange_request_path, exchange_request_path(request_record),
        offers_path, offer_messages_path(offer), profile_path, edit_profile_path, two_factor_path, root_path ].each do |path|
        get path
        expect(response).to have_http_status(:ok), "#{path} returned #{response.status}"
        expect(response.body).to include('lang="hi"')
        expect(response.body).not_to include("translation_missing", "Translation missing")
      end
    end

    it "shows Hindi on the admin pages" do
      sign_in create(:user, :ready, role: :admin)
      [ admin_root_path, admin_users_path ].each do |path|
        get path
        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include("translation_missing")
      end
    end

    it "shows the sign-in, sign-up and password pages in Hindi" do
      %w[/users/sign_in /users/sign_up /users/password/new /users/confirmation/new].each do |path|
        get path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include('lang="hi"')
        expect(response.body).not_to include("translation_missing")
      end
      get "/users/sign_in"
      expect(response.body).to include("लॉग इन करें")
    end

    it "shows Hindi validation messages" do
      sign_in user
      patch profile_path, params: { phone: "", profile: { date_of_birth: 10.years.ago.to_date.to_s } }
      expect(response.body).to include("जन्म तिथि")
    end

    it "shows Hindi flash messages" do
      sign_in create(:user)
      post exchange_requests_path, params: { exchange_request: { direction: "need_cash", amount_inr: 500, city: "Pune" } }
      expect(response).to redirect_to(edit_profile_path)
      follow_redirect!
      expect(response.body).to include("पहले अपना नाम, मोबाइल नंबर, शहर और जन्म तिथि जोड़ें")
    end
  end
end
