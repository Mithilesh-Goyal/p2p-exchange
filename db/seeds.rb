# Demo data for local development only. Safe to run repeatedly.
if Rails.env.development?
  people = [
    [ "admin@example.com",  :admin,  "Admin Demo",  "+919876500001", "Pune" ],
    [ "member@example.com", :member, "Meera Joshi",  "+919876500002", "Pune" ],
    [ "asha@example.com",   :member, "Asha Verma",   "+919876500003", "Pune" ],
    [ "ravi@example.com",   :member, "Ravi Kumar",   "+919876500004", "Pune" ]
  ]
  users = people.to_h do |email, role, name, phone, city|
    user = User.find_or_create_by!(email: email) do |u|
      u.password = "demo-password-123"
      u.role = role
      u.confirmed_at = Time.current
    end
    user.update!(phone: phone, status: :active)
    user.profile.update!(full_name: name, city: city, preferred_language: "en", date_of_birth: Date.new(1990, 1, 1))
    [ email, user ]
  end

  if ExchangeRequest.none?
    users["asha@example.com"].exchange_requests.create!(direction: :need_cash, amount_inr: 5000, city: "Pune", area: "Kothrud", note: "Evenings after 6pm")
    users["ravi@example.com"].exchange_requests.create!(direction: :need_transfer, amount_inr: 4500, city: "Pune", area: "Baner", note: "Can meet at a bank branch")
    users["ravi@example.com"].exchange_requests.create!(direction: :need_cash, amount_inr: 12_000, city: "Pune", area: "Viman Nagar")
  end
end

# Demo: Meera (member) has an accepted offer on Asha's request, so chat can be tried straight away.
if Rails.env.development? && Offer.none?
  asha_request = User.find_by!(email: "asha@example.com").exchange_requests.first
  offer = asha_request.offers.create!(responder: User.find_by!(email: "member@example.com"), message: "I can meet after 6pm in Kothrud.")
  offer.accept!
  offer.messages.create!(sender: asha_request.user, body: "Great, shall we meet at the bank branch near Kothrud depot?")
end
