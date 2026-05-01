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
    raise InvalidAmountError, "Deposit amount must be greater than zero" unless amount.to_d.positive?

    user.transaction do
      user.balance += amount.to_d
      user.save!
    end

    user
  end

  private

  attr_reader :user, :amount
end
