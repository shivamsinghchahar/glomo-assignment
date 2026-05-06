require "rails_helper"

RSpec.describe TransferService, type: :service do
  let(:sender) { create(:user, balance: 500.00) }
  let(:recipient) { create(:user, balance: 100.00) }

  describe ".call" do
    context "with valid transfer" do
      it "debits sender and credits recipient" do
        expect {
          TransferService.call(sender: sender, recipient: recipient, amount: 100.00)
        }.to change { sender.reload.balance }.by(-100.00)
         .and change { recipient.reload.balance }.by(100.00)
      end

      it "returns a transaction" do
        transaction = TransferService.call(sender: sender, recipient: recipient, amount: 100.00)
        expect(transaction).to be_a(Transaction)
      end

      it "creates a completed transaction" do
        transaction = TransferService.call(sender: sender, recipient: recipient, amount: 100.00)
        expect(transaction).to be_completed
      end
    end

    context "with insufficient balance" do
      it "raises InsufficientBalanceError" do
        expect {
          TransferService.call(sender: sender, recipient: recipient, amount: 600.00)
        }.to raise_error(TransferService::InsufficientBalanceError)
      end

      it "does not change balances" do
        original_sender_balance = sender.balance
        original_recipient_balance = recipient.balance
        begin
          TransferService.call(sender: sender, recipient: recipient, amount: 600.00)
        rescue TransferService::InsufficientBalanceError
          sender.reload
          recipient.reload
        end
        expect(sender.balance).to eq(original_sender_balance)
        expect(recipient.balance).to eq(original_recipient_balance)
      end

      it "creates a failed transaction" do
        transaction = nil
        begin
          TransferService.call(sender: sender, recipient: recipient, amount: 600.00)
        rescue TransferService::InsufficientBalanceError
          transaction = Transaction.last
        end
        expect(transaction).to be_failed
      end
    end

    context "with self-transfer" do
      it "raises SelfTransferError" do
        expect {
          TransferService.call(sender: sender, recipient: sender, amount: 100.00)
        }.to raise_error(TransferService::SelfTransferError, "Cannot transfer to yourself")
      end
    end

    context "with zero amount" do
      it "raises InvalidAmountError" do
        expect {
          TransferService.call(sender: sender, recipient: recipient, amount: 0)
        }.to raise_error(TransferService::InvalidAmountError, "Transfer amount must be greater than zero")
      end
    end

    context "with negative amount" do
      it "raises InvalidAmountError" do
        expect {
          TransferService.call(sender: sender, recipient: recipient, amount: -50.00)
        }.to raise_error(TransferService::InvalidAmountError, "Transfer amount must be greater than zero")
      end
    end

    context "with non-numeric amount" do
      it "raises InvalidAmountError" do
        expect {
          TransferService.call(sender: sender, recipient: recipient, amount: "abc")
        }.to raise_error(TransferService::InvalidAmountError, "Amount must be a valid number")
      end
    end

    context "with nil amount" do
      it "raises InvalidAmountError" do
        expect {
          TransferService.call(sender: sender, recipient: recipient, amount: nil)
        }.to raise_error(TransferService::InvalidAmountError, "Amount must be a valid number")
      end
    end

    context "with non-existent recipient" do
      it "raises RecipientNotFoundError" do
        expect {
          TransferService.call(sender: sender, recipient_id: "non-existent-id", amount: 100.00)
        }.to raise_error(TransferService::RecipientNotFoundError)
      end
    end
  end
end
