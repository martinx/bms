# spec/factories/borrow_records.rb
FactoryBot.define do
  factory :borrow_record do
    association :user
    association :book
    borrowed_at { Time.current }
    returned_at { nil }
    fee { nil }

    trait :returned do
      returned_at { Time.current }
      fee { book.fee }
    end

    trait :returned_recently do
      returned_at { 1.day.ago }
      fee { book.fee }
    end

    trait :returned_long_ago do
      returned_at { 30.days.ago }
      fee { book.fee }
    end

    trait :with_custom_fee do
      returned_at { Time.current }
      fee { 8.5 }
    end
  end
end
