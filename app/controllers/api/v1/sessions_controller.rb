class Api::V1::SessionsController < Api::V1::BaseController
  def create
    email = params[:email]
    pin = params[:pin]

    if email.blank? || pin.blank?
      render json: { error: "Missing email or PIN" }, status: :unprocessable_content
      return
    end

    result = AuthService.call(email: email, pin: pin)
    render json: { data: { token: result[:token] } }, status: :created
  rescue AuthService::AuthenticationError => e
    render json: { error: e.message }, status: :unauthorized
  end
end
