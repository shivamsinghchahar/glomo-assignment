require "rails_helper"

RSpec.describe "Api::V1::Balance", type: :request do
  let!(:user) { create(:user, email: "balance-test@example.com", pin: "1234", balance: 1500.00) }
  let(:token) { AuthService.call(email: user.email, pin: "1234")[:token] }

  describe "GET /api/v1/balance" do
    context "with valid token" do
      it "returns 200 with balance" do
        get "/api/v1/balance", headers: auth_headers

        expect(response).to have_http_status(:ok)
        expect(json_response["data"]["balance"]).to eq("1500.00")
      end
    end

    context "without token" do
      it "returns 401" do
        get "/api/v1/balance"

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with invalid token" do
      it "returns 401" do
        get "/api/v1/balance", headers: { "Authorization": "Bearer invalid-token" }

        expect(response).to have_http_status(:unauthorized)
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
