require "rails_helper"

RSpec.describe Transaction, type: :model do
  describe "validations" do
    describe "amount" do
      let(:sender) { create(:user) }
      let(:recipient) { create(:user) }
      subject { build(:transaction, sender: sender, recipient: recipient) }

      context "when amount is positive" do
        before { subject.amount = 100.00 }
        it { is_expected.to be_valid }
      end

      context "when amount is zero" do
        before { subject.amount = 0 }
        it { is_expected.not_to be_valid }
      end

      context "when amount is negative" do
        before { subject.amount = -50.00 }
        it { is_expected.not_to be_valid }
      end
    end
  end

  describe "associations" do
    let(:sender) { create(:user) }
    let(:recipient) { create(:user) }

    it "belongs to sender as User" do
      transaction = create(:transaction, sender: sender, recipient: recipient)
      expect(transaction.sender).to eq(sender)
    end

    it "belongs to recipient as User" do
      transaction = create(:transaction, sender: sender, recipient: recipient)
      expect(transaction.recipient).to eq(recipient)
    end
  end

  describe "enums" do
    it "defines status as pending, completed, failed" do
      transaction = create(:transaction, status: :pending)
      expect(transaction).to be_pending
      expect(transaction).not_to be_completed
      expect(transaction).not_to be_failed
    end
  end

  describe "scopes" do
    describe ".for_user" do
      let!(:sender) { create(:user) }
      let!(:recipient) { create(:user) }
      let!(:transaction) { create(:transaction, sender: sender, recipient: recipient) }

      context "when user is sender" do
        it "returns the transaction" do
          expect(Transaction.for_user(sender)).to include(transaction)
        end
      end

      context "when user is recipient" do
        it "returns the transaction" do
          expect(Transaction.for_user(recipient)).to include(transaction)
        end
      end

      context "when user is neither sender nor recipient" do
        let!(:other_user) { create(:user) }

        it "does not return the transaction" do
          expect(Transaction.for_user(other_user)).not_to include(transaction)
        end
      end
    end
  end
end
