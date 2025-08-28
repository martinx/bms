# spec/factories/users.rb
FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "test_user#{n}@bms.ai" }
    password { 'password123' }
    password_confirmation { 'password123' }
    balance { 100.0 }
  end
end
