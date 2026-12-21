FactoryBot.define do
  factory :message do
    offer { association :offer, status: :accepted }
    sender { offer.responder }
    body { "See you at 6" }
  end
end
