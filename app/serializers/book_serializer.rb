class BookSerializer < ActiveModel::Serializer
  attributes :id, :title, :isbn, :total_copies, :available_copies, :fee, :borrow_count, :total_income
end
