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

    def search_without_group
      search_state.params_for_search.except('group', 'page')
    end
  end
end
