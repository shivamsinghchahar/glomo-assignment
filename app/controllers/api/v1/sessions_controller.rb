class Api::V1::SessionsController < Api::V1::BaseController
  def create
    result = AuthService.call(email: session_params[:email], pin: session_params[:pin])
    render json: { data: { token: result[:token] } }, status: :created
  rescue AuthService::AuthenticationError => e
    render json: { error: e.message }, status: :unauthorized
  end

  private

  def session_params
  params.expect(session: [ :email, :pin ])
end
end
