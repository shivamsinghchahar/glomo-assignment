require "rails_helper"

RSpec.describe DepositService, type: :service do
  let(:user) { create(:user, balance: 100.00) }

  describe ".call" do
    context "with a valid amount" do
      it "increases the user balance" do
        expect {
          DepositService.call(user: user, amount: 50.00)
        }.to change { user.reload.balance }.by(50.00)
      end

      it "returns the updated user" do
        result = DepositService.call(user: user, amount: 50.00)

        expect(result).to eq(user)
      end
    end

    context "with a zero amount" do
      it "raises InvalidAmountError" do
        expect {
          DepositService.call(user: user, amount: 0)
        }.to raise_error(DepositService::InvalidAmountError, "Deposit amount must be greater than zero")
      end
    end

    context "with a negative amount" do
      it "raises InvalidAmountError" do
        expect {
          DepositService.call(user: user, amount: -10.00)
        }.to raise_error(DepositService::InvalidAmountError, "Deposit amount must be greater than zero")
      end
    end

    context "with a nil amount" do
      it "raises InvalidAmountError" do
        expect {
          DepositService.call(user: user, amount: nil)
        }.to raise_error(DepositService::InvalidAmountError, "Deposit amount must be greater than zero")
      end
    end

    context "with a string amount" do
      it "accepts a numeric string" do
        result = DepositService.call(user: user, amount: "25.50")

        expect(result.balance).to eq(125.50)
      end
    end
  end
end
