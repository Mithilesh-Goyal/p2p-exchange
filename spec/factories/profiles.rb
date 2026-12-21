FactoryBot.define do
  factory :profile do
    user
    full_name { "Asha Verma" }
    city { "Pune" }
    languages { [ "en" ] }
  end
end
