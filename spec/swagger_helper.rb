require 'rails_helper'

RSpec.configure do |config|
  config.swagger_root = Rails.root.to_s + '/swagger'

  config.swagger_docs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'Book Management System API',
        version: 'v1',
        description: 'API for managing book borrowing and returning operations'
      },
      servers: [
        {
          url: 'http://{defaultHost}',
          variables: {
            defaultHost: {
              default: 'localhost:3000'
            }
          }
        }
      ],
      components: {
        securitySchemes: {
          bearerAuth: {
            type: :http,
            scheme: :bearer,
            bearerFormat: 'JWT'
          }
        },

        schemas: {
          User: {
            type: :object,
            properties: {
              id: { type: :integer },
              email: { type: :string, format: :email },
              balance: { type: :number, format: :float },
              created_at: { type: :string, format: 'date-time' }
            },
            required: [ 'email', 'balance' ]
          },
          Book: {
            type: :object,
            properties: {
              id: { type: :integer },
              title: { type: :string },
              isbn: { type: :string },
              total_copies: { type: :integer },
              available_copies: { type: :integer },
              fee: { type: :number, format: :float }
            },
            required: [ 'title', 'isbn' ]
          }
        }
      }
    }
  }

  # Specify the format of the output
  config.swagger_format = :yaml
end
