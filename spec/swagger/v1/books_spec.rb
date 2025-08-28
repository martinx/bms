# spec/swagger/v1/books_spec.rb
require 'swagger_helper'

RSpec.describe 'Api::V1::Books', type: :request do
  let(:user) { create(:user) }
  let(:book) { create(:book, title: 'Test Book', total_copies: 5, fee: 5.0) }
  let(:auth_token) { JwtService.encode({ user_id: user.id }) }

  path '/api/v1/books' do
    get 'Get all books' do
      tags 'Books'
      produces 'application/json'
      security [ bearerAuth: [] ]
      description 'Retrieve list of all available books'

      parameter name: 'Authorization', in: :header, type: :string, description: 'Bearer token'

      response '200', 'books retrieved' do
        let(:Authorization) { "Bearer #{auth_token}" }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['books']).to be_an(Array)
        end
      end
    end
  end

  path '/api/v1/books/{id}' do
    get 'Get book details' do
      tags 'Books'
      produces 'application/json'
      security [ bearerAuth: [] ]
      description 'Retrieve detailed information about a specific book'

      parameter name: :id, in: :path, type: :integer, required: true, description: 'Book ID'
      parameter name: 'Authorization', in: :header, type: :string, description: 'Bearer token'

      response '200', 'book details retrieved' do
        let(:id) { book.id }
        let(:Authorization) { "Bearer #{auth_token}" }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['book']['title']).to eq('Test Book')
        end
      end

      response '404', 'book not found' do
        let(:id) { 999 }
        let(:Authorization) { "Bearer #{auth_token}" }

        run_test! do |response|
          data = JSON.parse(response.body)
          p data['error']
          expect(data['error']).to include('Couldn\'t find Book')
        end
      end
    end
  end

  path '/api/v1/books/borrow_book' do
    post 'Borrow a book' do
      tags 'Books'
      consumes 'application/json'
      produces 'application/json'
      security [ bearerAuth: [] ]
      description 'Borrow a book from the library'

      parameter name: :borrow_params, in: :body, schema: {
        type: :object,
        properties: {
          book_id: { type: :integer, example: 1 }
        },
        required: [ 'book_id' ]
      }
      parameter name: 'Authorization', in: :header, type: :string, description: 'Bearer token'

      response '200', 'book borrowed successfully' do
        let(:Authorization) { "Bearer #{auth_token}" }
        let(:borrow_params) { { book_id: book.id } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['message']).to eq('Book borrowed successfully')
          expect(data['borrow_record']).to be_present
        end
      end

      response '422', 'book not available' do
        let(:Authorization) { "Bearer #{auth_token}" }
        let(:unavailable_book) { create(:book, total_copies: 1, available_copies: 0) }
        let(:borrow_params) { { book_id: unavailable_book.id } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('Book is not available')
        end
      end
    end
  end

  path '/api/v1/books/return_book' do
    post 'Return a borrowed book' do
      tags 'Books'
      consumes 'application/json'
      produces 'application/json'
      security [ bearerAuth: [] ]
      description 'Return a previously borrowed book'

      parameter name: :return_params, in: :body, schema: {
        type: :object,
        properties: {
          book_id: { type: :integer, example: 1 }
        },
        required: [ 'book_id' ]
      }
      parameter name: 'Authorization', in: :header, type: :string, description: 'Bearer token'

      response '200', 'book returned successfully' do
        let(:Authorization) { "Bearer #{auth_token}" }
        let(:return_params) { { book_id: book.id } }

        before do
          # 先借一本书
          user.borrow_book(book)
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['message']).to eq('Book returned successfully')
          expect(data['fee_charged']).to eq(5.0)
        end
      end

      response '422', 'no active borrow record' do
        let(:Authorization) { "Bearer #{auth_token}" }
        let(:return_params) { { book_id: book.id } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('No active borrow record found')
        end
      end
    end
  end

  path '/api/v1/books/income' do
    get 'Get book income statistics' do
      tags 'Books'
      produces 'application/json'
      security [ bearerAuth: [] ]
      description 'Get income statistics for a specific book over a period'

      parameter name: :book_id, in: :query, type: :integer, required: true, description: 'Book ID'
      parameter name: :start_date, in: :query, type: :string, required: false, description: 'Start date (YYYY-MM-DD)'
      parameter name: :end_date, in: :query, type: :string, required: false, description: 'End date (YYYY-MM-DD)'
      parameter name: 'Authorization', in: :header, type: :string, description: 'Bearer token'

      response '200', 'income statistics retrieved' do
        let(:Authorization) { "Bearer #{auth_token}" }
        let(:book_id) { book.id }
        let(:start_date) { 1.month.ago.to_date.to_s }
        let(:end_date) { Date.today.to_s }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['book']).to be_present
          expect(data['total_income']).to be_a(Numeric)
        end
      end
    end
  end
end
