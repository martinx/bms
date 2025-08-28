class BorrowRecordSerializer < ActiveModel::Serializer
  attributes :id, :borrowed_at, :returned_at, :fee, :duration_days
  belongs_to :user
  belongs_to :book
end
