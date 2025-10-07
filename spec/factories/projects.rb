FactoryBot.define do
  factory :project do
    name { "Project #{Faker::Lorem.unique.word.capitalize}" }
    description { Faker::Lorem.sentence }
    status { 'active' }
    association :manager, factory: [:user, :manager]
  end
end


