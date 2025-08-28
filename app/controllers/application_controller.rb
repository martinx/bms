class ApplicationController < ActionController::API
  before_action :authenticate_request

  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
  rescue_from JWT::DecodeError, with: :invalid_token
  rescue_from JWT::ExpiredSignature, with: :expired_token

  protected

  def authenticate_request
    @current_user = find_user_from_token
    render json: { error: "Not Authorized" }, status: :unauthorized unless @current_user
  end

  def current_user
    @current_user
  end

  private
  def find_user_from_token
    return unless auth_header

    JwtService.verify(auth_header)
  end

  def auth_header
    request.headers["Authorization"]
  end

  def not_found(exception)
    render json: { error: exception.message }, status: :not_found
  end

  def unprocessable_entity(exception)
    render json: { error: exception.message }, status: :unprocessable_entity
  end

  def invalid_token
    render json: { error: "Invalid token" }, status: :unauthorized
  end

  def expired_token
    render json: { error: "Token has expired" }, status: :unauthorized
  end
end
