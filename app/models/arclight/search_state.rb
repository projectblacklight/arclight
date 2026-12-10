# frozen_string_literal: true

module Arclight
  # Arclight's additions to the Blacklight search state
  class SearchState < Blacklight::SearchState
    # An explicit `group` param ('true' or 'false') always wins. Otherwise, HTML search
    # results are grouped when Arclight::Engine.config.default_grouped_results is enabled,
    # unless the search is limited to a collection (e.g. a "This Collection" search),
    # only includes collection-level records, or lists bookmarks.
    #
    # @return [Boolean] whether the search results are grouped by collection
    def grouped?
      case params[:group]
      when 'true' then true
      when 'false' then false
      else default_grouped?
      end
    end

    # @return [Boolean] whether the search is limited to finding aids' top-level
    #   documents (see Arclight::Catalog.add_collections_filter)
    def collection_active?
      filter('collections').values == ['only']
    end

    # If the search is limited to a single repository, return the Repository object for it
    #
    # @return [Arclight::Repository, nil]
    def repository_faceted_on
      repos = filter('repository').values
      return unless repos.one?

      Arclight::Repository.find_by(name: repos.first)
    end

    private

    def default_grouped?
      Arclight::Engine.config.default_grouped_results &&
        controller.action_name == 'index' &&
        controller.controller_name != 'bookmarks' &&
        html_request? &&
        !collection_active? &&
        filter('collection').values.all?(&:blank?)
    end

    # Requests that accept any format (e.g. Accept: */*) are rendered as HTML
    def html_request?
      format = controller.request&.format
      format.present? && (format.html? || format == Mime::ALL)
    end
  end
end
