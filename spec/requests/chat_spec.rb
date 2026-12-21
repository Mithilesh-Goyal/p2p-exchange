require "rails_helper"

RSpec.describe "Chat" do
  let(:offer) { create(:offer).tap(&:accept!) }
  let(:poster) { offer.requester }
  let(:helper_user) { offer.responder }

  it "shows the chat to both participants" do
    [ poster, helper_user ].each do |u|
      sign_in u
      get offer_messages_path(offer)
      expect(response).to have_http_status(:ok)
      sign_out u
    end
  end

  it "keeps strangers out" do
    sign_in create(:user, :ready)
    get offer_messages_path(offer)
    expect(response).to redirect_to(root_path)
    post offer_messages_path(offer), params: { message: { body: "hi" } }
    expect(Message.count).to eq(0)
  end

  it "has no chat before the offer is accepted" do
    pending_offer = create(:offer)
    sign_in pending_offer.responder
    get offer_messages_path(pending_offer)
    expect(response).to redirect_to(root_path)
  end

  it "sends a message and shows it to the other person" do
    sign_in helper_user
    post offer_messages_path(offer), params: { message: { body: "Hello <b>there</b>" } }, as: :turbo_stream
    expect(response).to have_http_status(:no_content)
    sign_out helper_user
    sign_in poster
    get offer_messages_path(offer)
    expect(response.body).to include("Hello &lt;b&gt;there&lt;/b&gt;") # escaped, no HTML injection
  end

  it "marks the other person's messages as read when you open the chat" do
    message = create(:message, offer: offer, sender: helper_user)
    sign_in poster
    get offer_messages_path(offer)
    expect(message.reload.read_at).to be_present
  end

  it "stays readable but closed after the exchange is completed" do
    create(:message, offer: offer, sender: helper_user, body: "Thanks!")
    offer.confirm_done!(poster)
    offer.confirm_done!(helper_user)
    sign_in poster
    get offer_messages_path(offer)
    expect(response.body).to include("Thanks!", "This chat is closed")
    post offer_messages_path(offer), params: { message: { body: "late" } }
    expect(Message.where(body: "late")).to be_empty
  end

  it "shows an unread badge on the offers page" do
    create(:message, offer: offer, sender: helper_user)
    sign_in poster
    get offers_path
    expect(response.body).to include('class="unread">1')
  end
end
