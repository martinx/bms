module Api::V1
  class BooksController < ApplicationController
    # GET /api/v1/books
    def index
      books = Book.all
      render json: {
        books: ActiveModel::Serializer::CollectionSerializer.new(books, serializer: BookSerializer) 
      }
    end

    # GET /api/v1/books/:id
    def show
      book = Book.find(params[:id])
      render json: { 
        book: BookSerializer.new(book) 
      }
    end

    # POST /api/v1/books/:id/borrow
    def borrow_book
      book = Book.find(params[:book_id])
      result = current_user.borrow_book(book)

      if result[:success]
        render json: {
          message: "Book borrowed successfully",
          borrow_record: BorrowRecordSerializer.new(result[:borrow_record])
        }, status: :ok
      else
        render json: { error: result[:error] }, status: :unprocessable_entity
      end
    end

    # POST /api/v1/books/:id/return
    def return_book
      book = Book.find(params[:book_id])
      result = current_user.return_book(book)

      if result[:success]
        render json: {
          message: "Book returned successfully",
          fee_charged: result[:fee].to_f,
          remaining_balance: result[:remaining_balance]
        }, status: :ok
      else
        render json: { error: result[:error] }, status: :unprocessable_entity
      end
    end

    # GET /api/v1/books/:book_id/income
    def income
      book = Book.find(params[:book_id])
      start_date = params[:start_date] ? Date.parse(params[:start_date]) : 30.days.ago
      end_date = params[:end_date] ? Date.parse(params[:end_date]) : Date.today

      records = book.borrow_records.returned.where(returned_at: start_date..end_date)
      total_income = records.sum(:fee).to_f

      render json: {
        book: BookSerializer.new(book),
        period: { start_date: start_date, end_date: end_date },
        total_income: total_income,
        borrow_count: records.count
      }
    end
  end
end
