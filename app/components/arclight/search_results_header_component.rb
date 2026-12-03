# frozen_string_literal: true

module Arclight
  # Render the breadcrumbs and (visually hidden) page heading at the top of
  # the search results page
  class SearchResultsHeaderComponent < ViewComponent::Base
    # @param [Arclight::SearchState] search_state
    def initialize(search_state:)
      super()
      @search_state = search_state
    end

    # Returns the i18n-ed string to be used as the h1 in search results
    def header_text
      if (repo = @search_state.repository_faceted_on).present?
        t('arclight.search.repository_header', repository: repo.name)
      elsif @search_state.collection_active?
        t('arclight.search.collections_header')
      else
        t('blacklight.search.header')
      end
    end
  end
end
