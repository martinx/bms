# spec/swagger/v1/users_spec.rb
require 'swagger_helper'

RSpec.describe 'Api::V1::Users', type: :request do
  let(:user) { create(:user) }
  let(:auth_token) { JwtService.encode({ user_id: user.id }) }

  path '/api/v1/users' do
    post 'Create a new user' do
      tags 'Users'
      consumes 'application/json'
      produces 'application/json'
      description 'Register a new user account'

      parameter name: :user_params, in: :body, schema: {
        type: :object,
        properties: {
          user: {
            type: :object,
            properties: {
              email: { type: :string, example: 'newuser@bms.ai' },
              balance: { type: :number, example: 100.0 },
              password: { type: :string, example: 'password123' },
              password_confirmation: { type: :string, example: 'password123' }
            },
            required: [ 'email', 'balance', 'password', 'password_confirmation' ]
          }
        }
      }

      response '201', 'user created successfully' do
        let(:user_params) do
          {
            user: {
              email: 'newuser@bms.ai',
              balance: 100.0,
              password: 'password123',
              password_confirmation: 'password123'
            }
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['user']['email']).to eq('newuser@bms.ai')
          expect(data['token']).to be_present
        end
      end

      response '422', 'invalid request' do
        let(:user_params) do
          {
            user: {
              email: '',
              balance: 100.0,
              password: 'password123',
              password_confirmation: 'password123'
            }
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['errors']).to be_present
        end
      end
    end
  end

  path '/api/v1/users/account_status' do
    get 'Get user account status' do
      tags 'Users'
      produces 'application/json'
      security [ bearerAuth: [] ]
      description 'Get current user balance and borrowed books'

      parameter name: 'Authorization', in: :header, type: :string, description: 'Bearer token'

      response '200', 'account status retrieved' do
        let(:Authorization) { "Bearer #{auth_token}" }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['user']).to be_present
          expect(data['currently_borrowed_books']).to be_an(Array)
        end
      end

      response '401', 'unauthorized' do
        let(:id) { user.id }
        let(:Authorization) { '' }

        run_test!
      end

      # response '403', 'forbidden - access to other user data' do
      #   let(:other_user) { create(:user) }
      #   let(:id) { other_user.id }
      #   let(:Authorization) { "Bearer #{auth_token}" }

      #   run_test! do |response|
      #     data = JSON.parse(response.body)
      #     expect(data['error']).to eq('Unauthorized access')
      #   end
      # end
    end
  end

  path '/api/v1/users/reports' do
    get 'Get user borrowing reports' do
      tags 'Users'
      produces 'application/json'
      security [ bearerAuth: [] ]
      description 'Get user borrowing history and statistics'

      parameter name: :start_date, in: :query, type: :string, required: false, description: 'Start date (YYYY-MM-DD)'
      parameter name: :end_date, in: :query, type: :string, required: false, description: 'End date (YYYY-MM-DD)'
      parameter name: 'Authorization', in: :header, type: :string, description: 'Bearer token'

      response '200', 'reports retrieved' do
        let(:Authorization) { "Bearer #{auth_token}" }
        let(:start_date) { 1.month.ago.to_date.to_s }
        let(:end_date) { Date.today.to_s }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['user']).to be_present
          expect(data['total_books_borrowed']).to be_a(Integer)
          expect(data['total_amount_spent']).to be_a(Numeric)
        end
      end
    end
  end
end
