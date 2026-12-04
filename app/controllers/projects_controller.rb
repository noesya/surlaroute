class ProjectsController < ApplicationController
  include ResourceWithStructure

  def index
    base_scope = @region.present? ? @region.projects : Project.all
    @all_projects = base_scope.published
    @facets = Project::Facets.new(
      params[:facets],
      model: @all_projects,
      region: @region
    )
    # Au-delà de FacetedSearch::Facets.max_selected_values, la requête ne vient pas des liens de la page
    head :bad_request and return if @facets.too_many_selected_values?
    @projects = @facets.results.ordered_by_creation_date.page(params[:page])
    breadcrumb
  end

  def show
    @project = Project.find_by!(slug: params[:id])
    @actors = @project.actors.published.ordered
    @materials = @project.materials.published.ordered
    @technics = @project.technics.published.ordered
    @new_comment = User::Comment.new(about: @project) if can?(:create, User::Comment)
    breadcrumb
    add_breadcrumb @project
  end

  protected

  def breadcrumb
    super
    add_breadcrumb Project.model_name.human(count: 2), projects_path
  end

end
