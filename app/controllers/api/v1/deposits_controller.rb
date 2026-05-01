class Api::V1::DepositsController < Api::V1::BaseController
  before_action :authenticate_user

  def create
    user = DepositService.call(user: current_user, amount: deposit_params[:amount])
    render json: { data: { balance: format("%.2f", user.balance) } }
  rescue DepositService::InvalidAmountError => e
    render json: { error: e.message }, status: :unprocessable_content
  end

  private

  def deposit_params
  params.expect(deposit: [ :amount ])
end
end
