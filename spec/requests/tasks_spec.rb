require 'rails_helper'

def auth_header_for(user)
  token = JWT.encode({ user_id: user.id, exp: 24.hours.from_now.to_i }, Rails.application.secret_key_base)
  { 'Authorization' => "Bearer #{token}" }
end

RSpec.describe "Tasks API", type: :request do
  let!(:manager) { create(:user, :manager) }
  let!(:employee) { create(:user) }
  let!(:admin) { create(:user, :admin) }
  let!(:project) { create(:project, manager: manager) }

  describe "GET /tasks" do
    before do
      create(:task, project: project, assignee: employee)
    end

    it "requires auth" do
      get "/tasks"
      expect(response).to have_http_status(:unauthorized)
    end

    it "lists for admin" do
      get "/tasks", headers: auth_header_for(admin)
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["tasks"]).not_to be_empty
    end

    it "lists for manager by projects they manage" do
      get "/tasks", headers: auth_header_for(manager)
      body = JSON.parse(response.body)
      expect(body["tasks"]).to all(satisfy { |t| t["project"]["manager_id"] == manager.id })
    end

    it "lists for employee by assignee" do
      get "/tasks", headers: auth_header_for(employee)
      body = JSON.parse(response.body)
      assignee_ids = body["tasks"].map { |t| t["assignee"]["id"] }
      expect(assignee_ids).to all(eq(employee.id))
    end
  end

  describe "POST /tasks" do
    let(:valid_params) { { project_id: project.id, task: { title: 'New Task', assignee_id: employee.id, status: 'open', priority: 'high', due_date: Date.today + 3.days } } }

    it "rejects non-manager" do
      post "/tasks", params: valid_params, headers: auth_header_for(employee)
      expect(response).to have_http_status(:unauthorized)
    end

    it "rejects manager for other manager's project" do
      other_manager = create(:user, :manager)
      other_project = create(:project, manager: other_manager)
      post "/tasks", params: valid_params.merge(project_id: other_project.id), headers: auth_header_for(manager)
      expect(response).to have_http_status(:unauthorized)
    end

    it "creates task for owning manager" do
      post "/tasks", params: valid_params, headers: auth_header_for(manager)
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["title"]).to eq('New Task')
      expect(body["project"]["id"]).to eq(project.id)
    end
  end

  describe "GET /tasks/:id" do
    let!(:task) { create(:task, project: project, assignee: employee) }

    it "allows admin" do
      get "/tasks/#{task.id}", headers: auth_header_for(admin)
      expect(response).to have_http_status(:ok)
    end

    it "allows manager of the project" do
      get "/tasks/#{task.id}", headers: auth_header_for(manager)
      expect(response).to have_http_status(:ok)
    end

    it "allows assignee employee" do
      get "/tasks/#{task.id}", headers: auth_header_for(employee)
      expect(response).to have_http_status(:ok)
    end

    it "blocks other employee" do
      other_emp = create(:user)
      get "/tasks/#{task.id}", headers: auth_header_for(other_emp)
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "PATCH /tasks/:id" do
    let!(:task) { create(:task, project: project, assignee: employee) }

    it "updates for manager" do
      patch "/tasks/#{task.id}", params: { task: { status: 'done' } }, headers: auth_header_for(manager)
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["status"]).to eq('done')
    end
  end

  describe "DELETE /tasks/:id" do
    let!(:task) { create(:task, project: project, assignee: employee) }

    it "deletes for manager" do
      delete "/tasks/#{task.id}", headers: auth_header_for(manager)
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["message"]).to match(/deleted/i)
    end
  end
end


