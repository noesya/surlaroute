class ActorsController < ApplicationController
  include ResourceWithStructure

  def index
    @mode = params[:mode] || 'list'
    base_scope = @region.present? ? @region.actors : Actor.all
    @all_actors = base_scope.published
    @facets = Actor::Facets.new(
      params[:facets],
      model: @all_actors,
      region: @region
    )
    # Au-delà de FacetedSearch::Facets.max_selected_values, la requête ne vient pas des liens de la page
    head :bad_request and return if @facets.too_many_selected_values?
    @actors = @facets.results.ordered_by_creation_date
    @actors = @actors.page(params[:page]) if @mode == "list"
    breadcrumb
  end

  def show
    @actor = Actor.find_by!(slug: params[:id])
    @materials = @actor.materials.published.ordered
    @projects = @actor.projects.published.ordered
    @technics = @actor.technics.published.ordered
    @shows = @actor.shows.published.ordered_reverse.page params[:page]
    @new_comment = User::Comment.new(about: @actor) if can?(:create, User::Comment)

    breadcrumb
    add_breadcrumb @actor
  end

  protected

  def breadcrumb
    super
    add_breadcrumb t('ecosystem'), actors_path
  end

end
