# Book Management System API

## Overview

A RESTful API for managing book borrowing operations with JWT authentication. This system allows users to borrow and return books, track their reading history, and provides administrative insights into book usage and revenue.

## Tech Stack

- **Framework**: Ruby on Rails
- **Database**: SQLite
- **Authentication**: JWT with custom implementation
- **Testing**: RSpec with FactoryBot and Faker
- **Documentation**: RSwag for Swagger/OpenAPI documentation
- **Serialization**: ActiveModel Serializers

## API Endpoints

### Authentication Endpoints

| Method | Endpoint | Description | Authentication |
|--------|----------|-------------|----------------|
| `POST` | `/api/v1/auth/sign_in` | User login | Not required |
| `DELETE` | `/api/v1/auth/sign_out` | User logout | Required |

### User Endpoints

| Method | Endpoint | Description | Authentication |
|--------|----------|-------------|----------------|
| `POST` | `/api/v1/users` | Create new user | Not required |
| `GET` | `/api/v1/users/account_status` | Get user account status | Required |
| `GET` | `/api/v1/users/reports` | Get user borrowing reports | Required |

### Book Endpoints

| Method | Endpoint | Description | Authentication |
|--------|----------|-------------|----------------|
| `GET` | `/api/v1/books` | List all books | Required |
| `GET` | `/api/v1/books/:id` | Get book details | Required |
| `POST` | `/api/v1/books/borrow_book` | Borrow a book | Required |
| `POST` | `/api/v1/books/return_book` | Return a book | Required |
| `GET` | `/api/v1/books/income` | Get book income statistics | Required |

## Request/Response Examples

### User Registration
```bash
curl -X POST http://localhost:3000/api/v1/users \
  -H "Content-Type: application/json" \
  -d '{
    "user": {
      "email": "user@bms.ai",
      "balance": 100.0,
      "password": "password123",
      "password_confirmation": "password123"
    }
  }'
```

### User Login
```bash
curl -X POST http://localhost:3000/api/v1/auth/sign_in \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@bms.ai",
    "password": "password123"
  }'
```

### Borrow a Book
```bash
curl -X POST http://localhost:3000/api/v1/books/borrow \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "book_id": 1
  }'
```

## Postman Collection

### Importing the Collection

1. **Open Postman**
2. Click on the **Import** button
3. Select the `postman.json` file from your project directory
4. Click **Import** to add the collection to your workspace

### Collection Structure

The Postman collection includes:

- **Authentication Folder**: Sign in and sign out endpoints
- **Users Folder**: User management endpoints
- **Books Folder**: Book operations endpoints
- **Environment Variables**: Pre-configured variables for easy testing

### Environment Variables

The collection uses the following environment variables:

| Variable | Description | Example |
|----------|-------------|---------|
| `base_url` | API base URL | `http://localhost:3000` |
| `auth_token` | JWT authentication token | Automatically set after login |

### Using the Collection

1. **Set up Environment**:
   - Update `base_url` to match your server address
   - For local development: `http://localhost:3000`

2. **Authentication Flow**:
   - First run the **Sign In** request
   - The response will automatically set the `auth_token` variable
   - Subsequent requests will use this token automatically

3. **Testing Endpoints**:
   - All protected endpoints will use the stored auth token
   - You can manually override tokens if needed

### Example Workflow

1. **User Registration** (if needed):
   - Run `Create User` request to create a test account

2. **User Login**:
   - Run `Sign In` with credentials:
     - Email: `test@bms.ai`
     - Password: `password123`

3. **Book Operations**:
   - Run `Get All Books` to see available books
   - Run `Borrow Book` to borrow a book
   - Run `Return Book` to return a book

4. **View Reports**:
   - Run `Get User Account Status` to see current borrows
   - Run `Get User Reports` to see borrowing history

### Collection Features

- **Pre-configured Headers**: All requests have proper Content-Type headers
- **Test Scripts**: Automatic token extraction and validation
- **Environment Management**: Easy switching between environments
- **Documentation**: Each endpoint includes description and examples

### Exporting Updates

If you modify the collection in Postman:

1. Make your changes in Postman
2. Select the collection
3. Click the **...** menu
4. Select **Export**
5. Choose the format
6. Save over the existing `postman.json` file

## Database Design

### Users Table
```sql
CREATE TABLE users (
  id INTEGER PRIMARY KEY,
  email VARCHAR NOT NULL UNIQUE,
  balance DECIMAL(10,2) DEFAULT 0.0,
  password_digest VARCHAR NOT NULL,
  created_at DATETIME,
  updated_at DATETIME
);
```

### Books Table
```sql
CREATE TABLE books (
  id INTEGER PRIMARY KEY,
  title VARCHAR NOT NULL,
  isbn VARCHAR NOT NULL UNIQUE,
  total_copies INTEGER DEFAULT 1,
  available_copies INTEGER DEFAULT 1,
  fee DECIMAL(10,2) DEFAULT 5.0,
  total_income DECIMAL(10,2) DEFAULT 0.0,
  borrow_count INTEGER DEFAULT 0,
  created_at DATETIME,
  updated_at DATETIME
);
```

### Borrow Records Table
```sql
CREATE TABLE borrow_records (
  id INTEGER PRIMARY KEY,
  user_id INTEGER REFERENCES users(id),
  book_id INTEGER REFERENCES books(id),
  borrowed_at DATETIME NOT NULL,
  returned_at DATETIME,
  fee DECIMAL(10,2),
  created_at DATETIME,
  updated_at DATETIME
);
```

## Development Setup

```bash
# Clone and setup
git clone git@github.com:martinx/bms.git
cd bms
bundle install
rails db:create db:migrate db:seed

# Start server
rails server

# Generate documentation
rails rswag:specs:swaggerize
```

## API Documentation

Access interactive documentation at: `http://localhost:3000/api-docs`

The Swagger UI provides:
- Complete endpoint documentation
- Interactive testing interface
- Request/response schemas
- Authentication instructions


### Screenshot

![Postman Screenshot](postman_screenshot.png)