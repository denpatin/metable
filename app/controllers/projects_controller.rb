class ProjectsController < ApplicationController
  helper_method :project_home
  before_action :require_admin!, except: :index

  def index
    @projects = Current.user.reachable_projects.ready.ordered.to_a
    @project = Project.new
  end

  def create
    project = Project.new(params.expect(project: [:name]))
    if project.save
      project.provision!
      redirect_to(project_home(project), notice: t("flash.created", name: project.name))
    else
      redirect_to(root_path, alert: project.errors.full_messages.to_sentence)
    end
  end

  def destroy
    project = Project.find(params.expect(:id))
    project.remove!
    redirect_to(root_path, notice: t("flash.deleted", name: project.name))
  end

  private

  def project_home(project) = "/#{current_company.slug}-#{project.slug}/"

  def require_admin!
    redirect_to(root_path, alert: t("flash.not_allowed")) unless Current.user.admin?
  end
end
