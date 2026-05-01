require "rails_helper"

RSpec.describe "Api::V1::Deposits", type: :request do
  let!(:user) { create(:user, email: "deposit-test@example.com", pin: "1234", balance: 100.00) }
  let(:token) { AuthService.call(email: user.email, pin: "1234")[:token] }

  describe "POST /api/v1/deposit" do
    context "with valid amount" do
      it "returns 200 with updated balance" do
        post "/api/v1/deposit", params: { deposit: { amount: 50.00 } }, headers: auth_headers

        expect(response).to have_http_status(:ok)
        expect(json_response["data"]["balance"]).to eq("150.00")
      end
    end

    context "with zero amount" do
      it "returns 422" do
        post "/api/v1/deposit", params: { deposit: { amount: 0 } }, headers: auth_headers

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response["error"]).to eq("Deposit amount must be greater than zero")
      end
    end

    context "with negative amount" do
      it "returns 422" do
        post "/api/v1/deposit", params: { deposit: { amount: -10.00 } }, headers: auth_headers

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response["error"]).to eq("Deposit amount must be greater than zero")
      end
    end

    context "with non-numeric amount" do
      it "returns 422" do
        post "/api/v1/deposit", params: { deposit: { amount: "abc" } }, headers: auth_headers

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response["error"]).to eq("Amount must be a valid number")
      end
    end

    context "without token" do
      it "returns 401" do
        post "/api/v1/deposit", params: { deposit: { amount: 50.00 } }

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with missing amount" do
      it "returns 422" do
        post "/api/v1/deposit", params: {}, headers: auth_headers

        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  def auth_headers
    { "Authorization": "Bearer #{token}" }
  end

  def json_response
    JSON.parse(response.body)
  end
end
