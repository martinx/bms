# spec/factories/books.rb
FactoryBot.define do
  factory :book do
    sequence(:title) { |n| "Book Title #{n}" }
    sequence(:isbn) { |n| "978-#{n.to_s.rjust(10, '0')}" }
    total_copies { 5 }
    available_copies { 5 }
    fee { [ 5.0, 6.0, 7.0, 8.0 ].sample }
    total_income { 0.0 }
    borrow_count { 0 }

    trait :with_high_fee do
      fee { 10.0 }
    end

    trait :with_low_fee do
      fee { 3.0 }
    end

    trait :free do
      fee { 0.0 }
    end

    trait :unavailable do
      available_copies { 0 }
    end

    trait :limited_copies do
      total_copies { 1 }
      available_copies { 1 }
    end
  end
end
