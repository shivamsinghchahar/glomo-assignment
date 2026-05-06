class Api::V1::TransfersController < Api::V1::BaseController
  before_action :authenticate_user

  def create
    recipient = User.find_by(email: transfer_params[:recipient_email])
    transaction = TransferService.call(
      sender: current_user,
      recipient: recipient,
      amount: transfer_params[:amount]
    )
    render json: {
      data: {
        transaction_id: transaction.id,
        balance: format("%.2f", current_user.reload.balance)
      }
    }
  rescue TransferService::InvalidAmountError, TransferService::InsufficientBalanceError,
         TransferService::SelfTransferError, TransferService::RecipientNotFoundError => e
    render json: { error: e.message }, status: :unprocessable_content
  end

  private

  def transfer_params
    params.expect(transfer: [ :recipient_email, :amount ])
  end
end
