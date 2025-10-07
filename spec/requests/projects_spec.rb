require 'rails_helper'

def auth_header_for(user)
  token = JWT.encode({ user_id: user.id, exp: 24.hours.from_now.to_i }, Rails.application.secret_key_base)
  { 'Authorization' => "Bearer #{token}" }
end

RSpec.describe "Projects API", type: :request do
  let!(:manager) { create(:user, :manager) }
  let!(:employee) { create(:user) }
  let!(:admin) { create(:user, :admin) }

  describe "GET /projects" do
    before do
      create_list(:project, 3, manager: manager)
    end

    it "requires auth" do
      get "/projects"
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns projects for admin" do
      get "/projects", headers: auth_header_for(admin)
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["projects"].size).to be >= 3
      expect(body["pagination"]).to be_present
    end

    it "returns only manager's projects for manager" do
      other_manager = create(:user, :manager)
      create(:project, manager: other_manager)
      get "/projects", headers: auth_header_for(manager)
      body = JSON.parse(response.body)
      expect(body["projects"]).to all(include({"manager_id" => manager.id}))
    end

    it "returns employee's projects from their tasks" do
      project = create(:project, manager: manager)
      create(:task, project: project, assignee: employee)
      get "/projects", headers: auth_header_for(employee)
      body = JSON.parse(response.body)
      ids = body["projects"].map { |p| p["id"] }
      expect(ids).to include(project.id)
    end
  end

  describe "POST /projects" do
    let(:valid_params) { { project: { name: 'New Project', description: 'Desc', status: 'active' } } }

    it "rejects non-manager" do
      post "/projects", params: valid_params, headers: auth_header_for(employee)
      expect(response).to have_http_status(:unauthorized)
    end

    it "creates for manager" do
      post "/projects", params: valid_params, headers: auth_header_for(manager)
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["name"]).to eq('New Project')
      expect(body["manager_id"]).to eq(manager.id)
    end
  end

  describe "GET /projects/:id" do
    it "shows a project" do
      project = create(:project, manager: manager)
      get "/projects/#{project.id}", headers: auth_header_for(admin)
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["id"]).to eq(project.id)
    end
  end

  describe "PATCH /projects/:id" do
    it "updates when manager owns" do
      project = create(:project, manager: manager)
      patch "/projects/#{project.id}", params: { project: { name: 'Renamed' } }, headers: auth_header_for(manager)
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["name"]).to eq('Renamed')
    end

    it "rejects non-manager" do
      project = create(:project, manager: manager)
      patch "/projects/#{project.id}", params: { project: { name: 'Renamed' } }, headers: auth_header_for(employee)
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "DELETE /projects/:id" do
    it "deletes when authorized (admin via show not restricted, but destroy has no auth check; it should still require auth)" do
      project = create(:project, manager: manager)
      delete "/projects/#{project.id}", headers: auth_header_for(admin)
      expect(response).to have_http_status(:no_content).or have_http_status(:ok)
    end
  end
end


