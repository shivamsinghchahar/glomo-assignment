class Api::V1::BalancesController < Api::V1::BaseController
  before_action :authenticate_user

  def show
    render json: { data: { balance: format("%.2f", current_user.balance) } }
  end
end
