FactoryBot.define do
  factory :exchange_request do
    user { association :user, :ready }
    direction { :need_cash }
    amount_inr { 5_000 }
    city { "Pune" }
  end

  factory :offer do
    exchange_request
    responder { association :user, :ready }
    message { "I can meet tomorrow" }
  end
end
