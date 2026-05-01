require "rails_helper"

RSpec.describe User, type: :model do
  subject { build(:user) }

  describe "validations" do
    describe "email" do
      it "is valid with a proper email" do
        expect(subject).to be_valid
      end

      context "when email is missing" do
        before { subject.email = nil }
        it { is_expected.not_to be_valid }
      end

      context "when email format is invalid" do
        before { subject.email = "not-an-email" }
        it { is_expected.not_to be_valid }
      end

      context "when email is already taken" do
        let!(:existing_user) { create(:user, email: "duplicate@example.com") }
        before { subject.email = "duplicate@example.com" }
        it { is_expected.not_to be_valid }
      end
    end

    describe "PIN" do
      context "when PIN is missing" do
        before { subject.pin = nil }
        it { is_expected.not_to be_valid }
      end

      context "when PIN is not 4 digits" do
        before { subject.pin = "123" }
        it { is_expected.not_to be_valid }
      end

      context "when PIN is more than 4 digits" do
        before { subject.pin = "12345" }
        it { is_expected.not_to be_valid }
      end
    end

    describe "balance" do
      context "when balance is negative" do
        before { subject.balance = -1 }
        it { is_expected.not_to be_valid }
      end

      context "when balance is zero" do
        before { subject.balance = 0 }
        it { is_expected.to be_valid }
      end

      context "when balance is positive" do
        before { subject.balance = 100 }
        it { is_expected.to be_valid }
      end
    end
  end

  describe "normalizations" do
    it "downcases email on assignment" do
      user = build(:user, email: "Test@Example.COM")
      expect(user.email).to eq("test@example.com")
    end

    it "strips whitespace from email on assignment" do
      user = build(:user, email: "  test@example.com  ")
      expect(user.email).to eq("test@example.com")
    end
  end

  describe "authentication" do
    let(:user) { create(:user, pin: "1234") }

    it "authenticates with correct PIN" do
      expect(user.authenticate_pin("1234")).to eq(user)
    end

    it "rejects incorrect PIN" do
      expect(user.authenticate_pin("0000")).to be_falsey
    end
  end
end
