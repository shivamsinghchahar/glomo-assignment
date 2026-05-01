class DepositService
  class InvalidAmountError < StandardError; end

  def self.call(**args)
    new(**args).call
  end

  def initialize(user:, amount:)
    @user = user
    @amount = amount
  end

  def call
    begin
      numeric_amount = Float(amount)
    rescue ArgumentError, TypeError
      raise InvalidAmountError, "Amount must be a valid number"
    end

    raise InvalidAmountError, "Deposit amount must be greater than zero" unless numeric_amount.positive?

    user.transaction do
      user.balance += numeric_amount
      user.save!
    end

    user
  end

  private

  attr_reader :user, :amount
end
