FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "correct-horse-battery" }
    confirmed_at { Time.current }

    trait :ready do
      sequence(:phone) { |n| "+9198765#{format('%05d', n)}" }
      after(:create) { |u| u.profile.update!(full_name: "Test User #{u.id}", city: "Pune", date_of_birth: 30.years.ago.to_date) }
    end

    trait(:admin) { role { :admin } }
    trait(:suspended) { status { :suspended } }
  end
end
