FactoryBot.define do
  factory :user do
    email { Faker::Internet.email }
    pin { "1234" }
    balance { 1000.00 }
  end
end
