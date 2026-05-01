class Api::V1::BaseController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from JWT::DecodeError, with: :unauthorized
  rescue_from ActionController::ParameterMissing, with: :unprocessable

  private

  def authenticate_user
    token = request.headers["Authorization"]&.split("Bearer ")&.last
    raise JWT::DecodeError, "Missing or invalid token" unless token

    payload = JWT.decode(token, Rails.application.credentials.secret_key_base, true, algorithm: "HS256")[0]
    @current_user = User.find(payload["sub"])
  rescue JWT::DecodeError, ActiveRecord::RecordNotFound
    render json: { error: "Unauthorized" }, status: :unauthorized
  end

  def current_user
    @current_user
  end

  def not_found
    render json: { error: "Not found" }, status: :not_found
  end

  def unauthorized
    render json: { error: "Unauthorized" }, status: :unauthorized
  end

  def unprocessable(exception)
    render json: { error: exception.message }, status: :unprocessable_content
  end
end
