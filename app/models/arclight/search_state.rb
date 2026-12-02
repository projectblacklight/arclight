# frozen_string_literal: true

module Arclight
  # Arclight's additions to the Blacklight search state
  class SearchState < Blacklight::SearchState
    # @return [Boolean] whether the search results are grouped by collection
    # @see Arclight::GroupedResults.grouped?
    def grouped?
      Arclight::GroupedResults.grouped?(self)
    end

    # @return [Boolean] whether the search is limited to collection-level records
    def collection_active?
      filter('level').values == ['Collection']
    end

    # If the search is limited to a single repository, return the Repository object for it
    #
    # @return [Arclight::Repository, nil]
    def repository_faceted_on
      repos = filter('repository').values
      return unless repos.one?

      Arclight::Repository.find_by(name: repos.first)
    end
  end
end
