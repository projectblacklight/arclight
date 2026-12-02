# frozen_string_literal: true

module Arclight
  # Arclight's additions to the Blacklight search state
  class SearchState < Blacklight::SearchState
    # @return [Boolean] whether the search results are grouped by collection
    def grouped?
      params_for_search['group'] == 'true'
    end

    # @return [Boolean] whether the search is limited to collection-level records
    def collection_active?
      filter('level').values == ['Collection']
    end
  end
end
