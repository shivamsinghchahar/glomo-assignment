require "rails_helper"

RSpec.describe "Api::V1::Sessions", type: :request do
  let!(:user) { create(:user, email: "auth-test@example.com", pin: "1234") }

  describe "POST /api/v1/session" do
    context "with valid credentials" do
      it "returns 201 with a token" do
        post "/api/v1/session", params: { session: { email: "auth-test@example.com", pin: "1234" } }

        expect(response).to have_http_status(:created)
        expect(json_response["data"]["token"]).to be_present
      end
    end

    context "with invalid email" do
      it "returns 401" do
        post "/api/v1/session", params: { session: { email: "wrong@example.com", pin: "1234" } }

        expect(response).to have_http_status(:unauthorized)
        expect(json_response["error"]).to eq("Invalid email or PIN")
      end
    end

    context "with invalid PIN" do
      it "returns 401" do
        post "/api/v1/session", params: { session: { email: "auth-test@example.com", pin: "0000" } }

        expect(response).to have_http_status(:unauthorized)
        expect(json_response["error"]).to eq("Invalid email or PIN")
      end
    end

    context "with missing params" do
      it "returns 422" do
        post "/api/v1/session", params: {}

        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  def json_response
    JSON.parse(response.body)
  end
end
