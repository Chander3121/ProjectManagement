FactoryBot.define do
  factory :task do
    title { "Task #{Faker::Lorem.unique.word.capitalize}" }
    status { 'open' }
    due_date { Date.today + 7.days }
    priority { 'medium' }
    association :project
    association :assignee, factory: :user
  end
end


