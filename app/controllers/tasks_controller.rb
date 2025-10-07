class TasksController < ApplicationController
  before_action :set_task, only: [:show, :update, :destroy]
  before_action :authorize_manager!, only: [:create, :update]
  before_action :authorize_task_access!, only: [:show]

  # GET /tasks
  def index
    @tasks = case
             when current_user.admin?
               Task.includes(:project, :assignee).paginate(page: params[:page], per_page: 10)
             when current_user.manager?
               Task.includes(:project, :assignee)
                   .joins(:project)
                   .where(projects: { manager_id: current_user.id })
                   .paginate(page: params[:page], per_page: 10)
             else
               current_user.tasks
                           .includes(:project, :assignee)
                           .paginate(page: params[:page], per_page: 10)
             end

    render json: {
      tasks: @tasks.as_json(include: ['project', 'assignee']),
      pagination: {
        current_page: @tasks.current_page,
        total_pages: @tasks.total_pages,
        total_entries: @tasks.total_entries
      }
    }
  end

  def show
    render json: @task, include: ['project', 'assignee']
  end

  def create
    project = Project.find(params[:project_id])

    unless current_user.id == project.manager_id
      return render json: { error: 'Not authorized to create tasks for this project' }, status: :unauthorized
    end

    if project.tasks.exists?(title: task_params[:title])
      return render json: { error: 'Task title already exists in this project' }, status: :unprocessable_entity
    end

    @task = project.tasks.new(task_params)

    if @task.save
      render json: @task, include: ['assignee', 'project'], status: :created
    else
      render json: @task.errors, status: :unprocessable_entity
    end
  end

  def update
    if @task.update(task_params)
      render json: @task
    else
      render json: @task.errors, status: :unprocessable_entity
    end
  end

  def destroy
    @task.destroy
    render json: { message: 'Task deleted successfully.' }
  end

  private

  def set_task
    @task = Task.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :assignee_id, :status, :due_date, :priority)
  end

  def authorize_manager!
    render json: { error: 'Not Authorized' }, status: :unauthorized unless current_user.manager?
  end

  def authorize_task_access!
    return if current_user.admin?
    return if current_user.manager? && current_user.projects.exists?(id: @task.project_id)
    return if current_user.employee? && @task.assignee_id == current_user.id

    render json: { error: 'Not Authorized' }, status: :unauthorized
  end
end
