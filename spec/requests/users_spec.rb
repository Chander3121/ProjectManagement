require 'rails_helper'

RSpec.describe "Users API", type: :request do
  describe "POST /login" do
    let!(:user) { create(:user, email: 'user@example.com', password: 'Password123!') }

    it "returns token for valid credentials" do
      post "/login", params: { email: 'user@example.com', password: 'Password123!' }
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["token"]).to be_present
      expect(body["user"]["email"]).to eq('user@example.com')
    end

    it "returns unauthorized for invalid credentials" do
      post "/login", params: { email: 'user@example.com', password: 'wrong' }
      expect(response).to have_http_status(:unauthorized)
      body = JSON.parse(response.body)
      expect(body["error"]).to eq('Invalid credentials')
    end
  end
end


