# spec/swagger/v1/auth_spec.rb
require 'swagger_helper'

RSpec.describe 'Api::V1::Auth', type: :request do
  let(:user) { create(:user, email: 'test@bms.ai', password: 'password123') }

  path '/api/v1/auth/sign_in' do
    post 'User authentication' do
      tags 'Authentication'
      consumes 'application/json'
      produces 'application/json'
      description 'Authenticate user and return JWT token'

      parameter name: :credentials, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string, example: 'user@bms.ai' },
          password: { type: :string, example: 'password123' }
        },
        required: [ 'email', 'password' ]
      }

      response '200', 'successful authentication' do
        let(:credentials) { { email: user.email, password: 'password123' } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['user']).to be_present
          expect(data['token']).to be_present
        end
      end

      response '401', 'invalid credentials' do
        let(:credentials) { { email: user.email, password: 'wrongpassword' } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('Invalid email or password')
        end
      end

      response '422', 'missing parameters' do
        let(:credentials) { { email: user.email } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('Email and password are required')
        end
      end
    end
  end

  path '/api/v1/auth/sign_out' do
    delete 'User sign out' do
      tags 'Authentication'
      produces 'application/json'
      security [ bearerAuth: [] ]
      description 'Invalidate user session'

      parameter name: 'Authorization', in: :header, type: :string, description: 'Bearer token'

      response '200', 'successful sign out' do
        let(:user) { create(:user) }
        let(:Authorization) { "Bearer #{JwtService.encode({ user_id: user.id })}" }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['message']).to eq('Signed out successfully')
        end
      end

      response '401', 'no active session' do
        let(:Authorization) { '' }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('Not Authorized')
        end
      end
    end
  end
end
