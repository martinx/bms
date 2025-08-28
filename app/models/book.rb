# app/models/book.rb
class Book < ApplicationRecord
  has_many :borrow_records, dependent: :destroy
  has_many :users, through: :borrow_records

  validates :title, :isbn, presence: true
  validates :total_copies, :available_copies, numericality: {
    only_integer: true, greater_than_or_equal_to: 0
  }
  validates :total_income, :fee, numericality: { greater_than_or_equal_to: 0 }

  def borrow_fee
    fee
  end

  def available?
    available_copies.positive?
  end

  def borrow
    return false unless available?

    update!(
      available_copies: available_copies - 1,
      borrow_count: borrow_count + 1
    )
  end

  def return_book
    update!(available_copies: available_copies + 1)
  end

  def add_income(amount)
    update!(total_income: total_income + amount)
  end

  class<<self
    # For db:seed purpose
    # Update available_copies for all books based on active borrow records
    def update_all_availabilities
      Book.find_each do |book|
        borrowed_count = book.borrow_records.active.count
        new_available_copies = book.total_copies - borrowed_count
        book.update(available_copies: new_available_copies)
      end
    end
  end
end
