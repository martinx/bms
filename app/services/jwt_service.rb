# app/services/jwt_service.rb
class JwtService
  class<<self
    def encode(payload)
      JWT.encode(
        payload,
        jwt_secret_key,
        "HS256"
      )
    end

    def decode(token)
      JWT.decode(
        token,
        jwt_secret_key,
        true,
        algorithm: "HS256"
      ).first
    rescue JWT::DecodeError, JWT::ExpiredSignature
      nil
    end

    def verify(auth_header)
      return nil unless auth_header

      token = auth_header.split(" ").last
      payload = decode(token)
      User.find(payload["user_id"]) if payload
    end

    private
    # Just for demonstration; in production, use Rails.application.credentials or ENV variables
    def jwt_secret_key
      "fake_secret_key" # Rails.application.credentials.jwt_secret_key --- IGNORE ---
    end
  end
end
