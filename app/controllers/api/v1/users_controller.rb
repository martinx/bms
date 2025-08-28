module Api::V1
  class UsersController < ApplicationController
    skip_before_action :authenticate_request, only: [ :create ]

    # POST /api/v1/users
    def create
      user = User.new(user_params)

      if user.save
        token = JwtService.encode({ user_id: user.id, exp: 24.hours.from_now.to_i })

        render json: {
          user: UserSerializer.new(user),
          token: token
        }, status: :created
      else
        render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
      end
    end

    # GET /api/v1/users/:id/account_status
    def account_status
      user = current_user
      render json: {
        user: UserSerializer.new(user),
        currently_borrowed_books: ActiveModel::Serializer::CollectionSerializer.new(
          user.currently_borrowed_books, serializer: BookSerializer
        )
      }
    end

    # GET /api/v1/users/:id/reports
    def reports
      user = current_user
      start_date = params[:start_date] ? Date.parse(params[:start_date]) : Date.today.beginning_of_month
      end_date = params[:end_date] ? Date.parse(params[:end_date]) : Date.today.end_of_month

      records = user.borrow_records.in_period(start_date, end_date).returned

      render json: {
        user: UserSerializer.new(user),
        period: { start_date: start_date, end_date: end_date },
        total_books_borrowed: records.count,
        total_amount_spent: records.sum(:fee).to_f,
        borrow_records: ActiveModel::Serializer::CollectionSerializer.new(
          records, serializer: BorrowRecordSerializer
        )
      }
    end

    private
    def user_params
      params.require(:user).permit(:email, :balance, :password, :password_confirmation)
    end
  end
end
