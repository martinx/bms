class CreateBooks < ActiveRecord::Migration[8.0]
  def change
    create_table :books do |t|
      t.string :title, null: false
      t.string :isbn, null: false, index: { unique: true }

      t.decimal :fee, default: nil, precision: 10, scale: 2

      t.integer :total_copies, null: false, default: 1
      t.integer :available_copies, null: false, default: 1
      t.decimal :total_income, null: false, default: 0.0, precision: 10, scale: 2
      t.integer :borrow_count, null: false, default: 0

      t.timestamps
    end
  end
end
