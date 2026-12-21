FactoryBot.define do
  factory :profile do
    user
    full_name { "Asha Verma" }
    city { "Pune" }
    preferred_language { "en" }
  end
end
