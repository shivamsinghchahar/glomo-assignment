FactoryBot.define do
  factory :transaction do
    association :sender, factory: :user
    association :recipient, factory: :user
    amount { 100.00 }
    status { :pending }
  end
end
