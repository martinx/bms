# app/models/user.rb
class User < ApplicationRecord
  has_secure_password

  has_many :borrow_records, dependent: :destroy
  has_many :books, through: :borrow_records

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :balance, numericality: { greater_than_or_equal_to: 0 }
  validates :password, presence: true, length: { minimum: 6 }, on: :create
  validates :password_confirmation, presence: true, on: :create

  def currently_borrowed_books
    books.joins(:borrow_records).where(borrow_records: { returned_at: nil })
  end

  def active_borrow_records
    borrow_records.where(returned_at: nil)
  end

  def can_borrow?(fee)
    balance >= fee
  end

  def deduct_balance(amount)
    update!(balance: balance - amount)
  end

  def sufficient_balance?(amount)
    balance >= amount
  end

  # Borrow book method
  def borrow_book(book)
    return { success: false, error: "Book is not available" } unless book.available?
    return { success: false, error: "User has already borrowed this book" } if has_borrowed_book?(book)
    return { success: false, error: "Insufficient balance" } unless can_borrow?(book.borrow_fee)

    ActiveRecord::Base.transaction do
      # Create borrow record
      borrow_record = borrow_records.create!(
        book: book,
        borrowed_at: Time.current
      )

      # Update book inventory
      book.borrow

      { success: true, borrow_record: borrow_record }
    end
  rescue ActiveRecord::RecordInvalid => e
    { success: false, error: e.message }
  end

  # Return book method
  def return_book(book)
    borrow_record = active_borrow_records.find_by(book: book)
    return { success: false, error: "No active borrow record found" } unless borrow_record

    ActiveRecord::Base.transaction do
      # Calculate fee and deduct
      fee = book.borrow_fee
      deduct_balance(fee)
      book.add_income(fee)

      # Mark as returned and update book inventory
      borrow_record.return(fee)
      book.return_book

      { success: true, fee: fee, remaining_balance: balance }
    end
  rescue ActiveRecord::RecordInvalid => e
    { success: false, error: e.message }
  end

  # Check if user has borrowed a book
  def has_borrowed_book?(book)
    active_borrow_records.where(book: book).exists?
  end

  # Get borrow history
  def borrow_history
    borrow_records.returned.order(returned_at: :desc)
  end
end
