class TransferService < ApplicationService
  class InvalidAmountError < StandardError; end
  class InsufficientBalanceError < StandardError; end
  class SelfTransferError < StandardError; end
  class RecipientNotFoundError < StandardError; end

  def initialize(sender:, recipient: nil, recipient_id: nil, amount:)
    @sender = sender
    @recipient = recipient
    @recipient_id = recipient_id
    @amount = amount
  end

  def call
    validate_amount!
    validate_recipient!
    validate_not_self_transfer!

    perform_transfer
  end

  private

  attr_reader :sender, :recipient, :recipient_id, :amount

  def numeric_amount
    @numeric_amount ||= Float(amount)
  end

  def resolved_recipient
    @resolved_recipient ||= recipient || find_recipient
  end

  def find_recipient
    User.find(recipient_id)
  rescue ActiveRecord::RecordNotFound
    nil
  end

  def perform_transfer
    transaction = Transaction.create!(
      sender: sender,
      recipient: resolved_recipient,
      amount: numeric_amount,
      status: :pending
    )

    ActiveRecord::Base.transaction do
      sender.lock!
      resolved_recipient.lock!
      raise InsufficientBalanceError, "Insufficient balance" unless sender.balance >= numeric_amount

      sender.balance -= numeric_amount
      sender.save!

      resolved_recipient.balance += numeric_amount
      resolved_recipient.save!

      transaction.completed!
    end

    transaction.reload
  rescue InsufficientBalanceError => e
    transaction.failed!
    raise e
  end

  def validate_amount!
    raise InvalidAmountError, "Amount must be a valid number" unless amount_is_valid?
    raise InvalidAmountError, "Transfer amount must be greater than zero" unless numeric_amount.positive?
  end

  def amount_is_valid?
    Float(amount)
    true
  rescue ArgumentError, TypeError
    false
  end

  def validate_recipient!
    raise RecipientNotFoundError, "Recipient not found" unless resolved_recipient
  end

  def validate_not_self_transfer!
    raise SelfTransferError, "Cannot transfer to yourself" if sender.id == resolved_recipient.id
  end
end
