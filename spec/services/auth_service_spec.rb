require "rails_helper"

RSpec.describe AuthService, type: :service do
  describe ".call" do
    let!(:user) { create(:user, email: test_email, pin: "1234") }
    let(:test_email) { "auth-test@example.com" }

    context "with valid credentials" do
      it "returns a token" do
        result = AuthService.call(email: test_email, pin: "1234")

        expect(result[:token]).to be_present
        expect(result[:user]).to eq(user)
      end

      it "returns a token containing the user ID" do
        result = AuthService.call(email: test_email, pin: "1234")
        payload = JWT.decode(result[:token], Rails.application.credentials.secret_key_base, true, algorithm: "HS256")[0]

        expect(payload["sub"]).to eq(user.id)
      end

      it "returns a token with an expiration" do
        result = AuthService.call(email: test_email, pin: "1234")
        payload = JWT.decode(result[:token], Rails.application.credentials.secret_key_base, true, algorithm: "HS256")[0]

        expect(payload["exp"]).to be_present
      end
    end

    context "with invalid email" do
      it "raises AuthenticationError" do
        expect {
          AuthService.call(email: "unknown@example.com", pin: "1234")
        }.to raise_error(AuthService::AuthenticationError, "Invalid email or PIN")
      end
    end

    context "with invalid PIN" do
      it "raises AuthenticationError" do
        expect {
          AuthService.call(email: test_email, pin: "0000")
        }.to raise_error(AuthService::AuthenticationError, "Invalid email or PIN")
      end
    end

    context "with missing email" do
      it "raises AuthenticationError" do
        expect {
          AuthService.call(email: nil, pin: "1234")
        }.to raise_error(AuthService::AuthenticationError, "Invalid email or PIN")
      end
    end

    context "with missing PIN" do
      it "raises AuthenticationError" do
        expect {
          AuthService.call(email: test_email, pin: nil)
        }.to raise_error(AuthService::AuthenticationError, "Invalid email or PIN")
      end
    end
  end
end
