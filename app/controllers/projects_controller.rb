class ProjectsController < ApplicationController
  before_action :set_project, only: [:show, :update, :destroy]
  before_action :authorize_manager!, only: [:create, :update]

  # GET /projects
  def index
    if current_user.admin?
      @projects = Project.includes(tasks: :assignee, :manager).paginate(page: params[:page], per_page: 10)
    elsif current_user.manager?
      @projects = current_user.projects.includes(tasks: :assignee).paginate(page: params[:page], per_page: 10)
    else
      @projects = current_user.tasks.includes(:project).map(&:project).uniq
      page = (params[:page] || 1).to_i
      per_page = 10
      total = @projects.count
      paginated = @projects.slice((page - 1) * per_page, per_page) || []

      return render json: {
        projects: paginated.as_json(include: ['tasks.assignee', 'manager']),
        pagination: {
          current_page: page,
          total_pages: (total.to_f / per_page).ceil,
          total_entries: total
        }
      }
    end

    render json: {
      projects: @projects.as_json(include: ['tasks.assignee', 'manager']),
      pagination: {
        current_page: @projects.current_page,
        total_pages: @projects.total_pages,
        total_entries: @projects.total_entries
      }
    }
  end

  def index
    if current_user.admin?
      @projects = Project.includes(tasks: :assignee, :manager)
                         .paginate(page: params[:page], per_page: 10)
    elsif current_user.manager?
      @projects = current_user.projects
                              .includes(tasks: :assignee)
                              .paginate(page: params[:page], per_page: 10)
    else
      projects = current_user.tasks.includes(:project).map(&:project).uniq
      page = (params[:page] || 1).to_i
      per_page = 10
      total = projects.count
      paginated = projects.slice((page - 1) * per_page, per_page) || []

      return render json: {
        projects: paginated.as_json(include: ['tasks.assignee', 'manager']),
        pagination: {
          current_page: page,
          total_pages: (total.to_f / per_page).ceil,
          total_entries: total
        }
      }
    end

    render json: {
      projects: @projects.as_json(include: ['tasks.assignee', 'manager']),
      pagination: {
        current_page: @projects.current_page,
        total_pages: @projects.total_pages,
        total_entries: @projects.total_entries
      }
    }
  end

  def show
    render json: @project, include: ['tasks.assignee', 'manager']
  end

  def update
    if @project.update(project_params)
      render json: @project
    else
      render json: @project.errors, status: :unprocessable_entity
    end
  end

  def destroy
    @project.destroy
  end

  # POST /projects
  def create
    @project = Project.new(project_params.merge(manager_id: current_user.id))

    if @project.save
      render json: @project, status: :created
    else
      render json: @project.errors, status: :unprocessable_entity
    end
  end

  private

  def set_project
    @project = Project.find(params[:id])
  end

  def project_params
    params.require(:project).permit(:name, :description, :status)
  end

  def authorize_manager!
    render json: { error: 'Not Authorized' }, status: :unauthorized unless current_user.manager?
  end
end
