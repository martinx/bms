module Api::V1
  class AuthController < ApplicationController
    skip_before_action :authenticate_request, only: [ :sign_in ]
    before_action :validate_sign_in_params, only: [ :sign_in ]

    # POST /api/v1/auth/sign_in
    def sign_in
      user = User.find_by(email: sign_in_params[:email])

      if user&.authenticate(sign_in_params[:password])
        token = JwtService.encode({ user_id: user.id, exp: 24.hours.from_now.to_i })

        render json: {
          user: UserSerializer.new(user),
          token: token
        }, status: :ok
      else
        render json: { error: "Invalid email or password" }, status: :unauthorized
      end
    end

    # DELETE /api/v1/auth/sign_out
    def sign_out
      # todo: In a real application, you might want to handle token blacklisting here.
      render json: { message: "Signed out successfully" }, status: :ok
    end

    private
    def sign_in_params
      if params[:auth].present?
        params.require(:auth).permit(:email, :password)
      else
        params.permit(:email, :password)
      end
    end

    def validate_sign_in_params
      if sign_in_params[:email].blank? || sign_in_params[:password].blank?
        render json: { error: "Email and password are required" }, status: :unprocessable_entity
      end
    end
  end
end
