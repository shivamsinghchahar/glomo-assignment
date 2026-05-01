class Api::V1::DepositsController < Api::V1::BaseController
  before_action :authenticate_user

  def create
    amount = params[:amount]

    if amount.blank?
      render json: { error: "Missing amount" }, status: :unprocessable_content
      return
    end

    user = DepositService.call(user: current_user, amount: amount)
    render json: { data: { balance: format("%.2f", user.balance) } }
  rescue DepositService::InvalidAmountError => e
    render json: { error: e.message }, status: :unprocessable_content
  end
end
