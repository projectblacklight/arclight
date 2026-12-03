# frozen_string_literal: true

module Arclight
  # Render the Repositories and Collections links in the masthead
  class MainMenuLinksComponent < Blacklight::Component
    delegate :arclight_engine, :on_repositories_index?, :search_state, to: :helpers

    # Controllers that don't include Arclight::Catalog (e.g. the repositories page)
    # render the masthead with a plain Blacklight::SearchState
    def collection_active_class
      'active' if search_state.respond_to?(:collection_active?) && search_state.collection_active?
    end

    # the Repositories menu item is only active on the Repositories index page
    def repositories_active_class
      'active' if on_repositories_index?
    end
  end
end
