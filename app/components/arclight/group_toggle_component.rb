# frozen_string_literal: true

module Arclight
  # Render the "All results" / "Grouped by collection" toggle for search results
  class GroupToggleComponent < Blacklight::Component
    def initialize(**)
      super()
    end

    delegate :search_state, to: :helpers
    delegate :grouped?, to: :search_state

    def search_with_group
      search_state.params_for_search.merge('group' => 'true').except('page')
    end

    # Explicitly turn off grouping, since results may be grouped by default
    def search_without_group
      search_state.params_for_search.merge('group' => 'false').except('page')
    end
  end
end
