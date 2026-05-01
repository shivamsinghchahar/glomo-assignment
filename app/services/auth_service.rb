class AuthService
  class AuthenticationError < StandardError; end

  TOKEN_EXPIRY = 24.hours

  def self.call(**args)
    new(**args).call
  end

  def initialize(email:, pin:)
    @email = email
    @pin = pin
  end

  def call
    user = User.find_by(email: email)
    raise AuthenticationError, "Invalid email or PIN" unless user&.authenticate_pin(pin.to_s)

    { token: generate_token(user), user: user }
  end

  private

  attr_reader :email, :pin

  def generate_token(user)
    payload = { sub: user.id, exp: TOKEN_EXPIRY.from_now.to_i }
    JWT.encode(payload, Rails.application.credentials.secret_key_base, "HS256")
  end
end
