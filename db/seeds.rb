# db/seeds.rb
puts "Starting to create seed data..."

# Create test users with bms.ai email
user1 = User.create!(
  email: 'user1@bms.ai',
  password: 'password123',
  password_confirmation: 'password123',
  balance: 100.50
)

user2 = User.create!(
  email: 'user2@bms.ai',
  password: 'password123',
  password_confirmation: 'password123',
  balance: 50.00
)

puts "Created user: #{user1.email} (balance: #{user1.balance})"
puts "Created user: #{user2.email} (balance: #{user2.balance})"

# Create test books with different pricing
books_data = [
  { title: 'Ruby Programming', isbn: '9781234567890', total_copies: 5, fee: 5.0 },
  { title: 'Rails API Development', isbn: '9781234567891', total_copies: 3, fee: 6.0 },
  { title: 'PostgreSQL for Developers', isbn: '9781234567892', total_copies: 2, fee: 4.5 },
  { title: 'Docker Essentials', isbn: '9781234567893', total_copies: 4, fee: 7.0 },
  { title: 'Free E-book', isbn: '9781234567894', total_copies: 10, fee: 0.0 }
]

books = books_data.map do |book_data|
  Book.create!(book_data.merge(
    available_copies: book_data[:total_copies],
    total_income: 0.0,
    borrow_count: 0
  ))
end

books.each do |book|
  puts "Created book: #{book.title} (fee: #{book.fee}, stock: #{book.available_copies}/#{book.total_copies})"
end

# Create test borrow record
borrow_record = user1.borrow_book(books.first)
if borrow_record[:success]
  puts "Created borrow record: #{user1.email} borrowed #{books.first.title}"
else
  puts "Borrow failed: #{borrow_record[:error]}"
end

# Update book availability
puts "Updating book availability..."
Book.update_all_availabilities

puts "Seed data creation completed!"
puts "Total created:"
puts "- #{User.count} users"
puts "- #{Book.count} books"
puts "- #{BorrowRecord.count} borrow records"
puts "Final book availabilities:"
Book.all.each do |book|
  puts "- #{book.title}: #{book.available_copies}/#{book.total_copies} available"
end
puts "Final user balances:"
User.all.each do |user|
  puts "- #{user.email}: balance #{user.balance}"
end
puts "Seed data creation finished."
