FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "Password123!" }
    role { :employee }

    trait :admin do
      role { :admin }
    end

    trait :manager do
      role { :manager }
    end
  end
end


