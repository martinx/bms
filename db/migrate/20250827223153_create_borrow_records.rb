class CreateBorrowRecords < ActiveRecord::Migration[8.0]
  def change
    create_table :borrow_records do |t|
      t.references :user, null: false, foreign_key: true
      t.references :book, null: false, foreign_key: true
      t.datetime :borrowed_at
      t.datetime :returned_at
      t.decimal :fee, precision: 10, scale: 2


      t.timestamps
    end

    add_index :borrow_records, [ :user_id, :book_id, :returned_at ]
  end
end
