# app/models/borrow_record.rb
class BorrowRecord < ApplicationRecord
  belongs_to :user
  belongs_to :book

  validates :borrowed_at, presence: true

  scope :active, -> { where(returned_at: nil) }
  scope :returned, -> { where.not(returned_at: nil) }
  scope :in_period, ->(start_date, end_date) { where(borrowed_at: start_date..end_date) }

  def return(fee)
    update!(returned_at: Time.current, fee: fee)
  end

  def active?
    returned_at.nil?
  end

  def duration_days
    return 0 if returned_at.nil?
    ((returned_at - borrowed_at) / 1.day).round
  end
end
