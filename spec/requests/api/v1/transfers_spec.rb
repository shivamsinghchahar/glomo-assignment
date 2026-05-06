require "rails_helper"

RSpec.describe "Api::V1::Transfers", type: :request do
  let!(:sender) { create(:user, email: "sender@example.com", pin: "1234", balance: 500.00) }
  let!(:recipient) { create(:user, email: "recipient@example.com", pin: "5678", balance: 100.00) }
  let(:token) { AuthService.call(email: sender.email, pin: "1234")[:token] }

  describe "POST /api/v1/transfers" do
    context "with valid transfer" do
      it "returns 200 with transaction details" do
        post "/api/v1/transfers",
          params: { transfer: { recipient_email: recipient.email, amount: 100.00 } },
          headers: auth_headers

        expect(response).to have_http_status(:ok)
        expect(json_response["data"]["transaction_id"]).to be_present
        expect(json_response["data"]["balance"]).to eq("400.00")
      end
    end

    context "with insufficient balance" do
      it "returns 422" do
        post "/api/v1/transfers",
          params: { transfer: { recipient_email: recipient.email, amount: 600.00 } },
          headers: auth_headers

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response["error"]).to eq("Insufficient balance")
      end
    end

    context "with self-transfer" do
      it "returns 422" do
        post "/api/v1/transfers",
          params: { transfer: { recipient_email: sender.email, amount: 100.00 } },
          headers: auth_headers

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response["error"]).to eq("Cannot transfer to yourself")
      end
    end

    context "with zero amount" do
      it "returns 422" do
        post "/api/v1/transfers",
          params: { transfer: { recipient_email: recipient.email, amount: 0 } },
          headers: auth_headers

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response["error"]).to eq("Transfer amount must be greater than zero")
      end
    end

    context "with negative amount" do
      it "returns 422" do
        post "/api/v1/transfers",
          params: { transfer: { recipient_email: recipient.email, amount: -50.00 } },
          headers: auth_headers

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response["error"]).to eq("Transfer amount must be greater than zero")
      end
    end

    context "with non-existent recipient" do
      it "returns 422" do
        post "/api/v1/transfers",
          params: { transfer: { recipient_email: "nonexistent@example.com", amount: 100.00 } },
          headers: auth_headers

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response["error"]).to eq("Recipient not found")
      end
    end

    context "without token" do
      it "returns 401" do
        post "/api/v1/transfers",
          params: { transfer: { recipient_email: recipient.email, amount: 100.00 } }

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with missing recipient_email" do
      it "returns 422" do
        post "/api/v1/transfers",
          params: { transfer: { amount: 100.00 } },
          headers: auth_headers

        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    def auth_headers
      { "Authorization": "Bearer #{token}" }
    end

    def json_response
      JSON.parse(response.body)
    end
  end
end
