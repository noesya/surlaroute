class ToursController < ApplicationController
  include ResourceWithStructure

  def index
    base_scope = @region.present? ? @region.tours : Tour.all
    @all_tours = base_scope.published
    @facets = Tour::Facets.new(
      params[:facets],
      model: @all_tours,
      region: @region
    )
    # Au-delà de FacetedSearch::Facets.max_selected_values, la requête ne vient pas des liens de la page
    head :bad_request and return if @facets.too_many_selected_values?
    @tours = @facets.results.ordered_by_creation_date.page(params[:page])
    breadcrumb
  end

  def show
    @tour = Tour.find_by!(slug: params[:id])
    @shows = @tour.shows.ordered
    @new_comment = User::Comment.new(about: @tour) if can?(:create, User::Comment)
    breadcrumb
    add_breadcrumb @tour
  end

  protected

  def breadcrumb
    super
    add_breadcrumb Tour.model_name.human(count: 2), tours_path
  end

end
