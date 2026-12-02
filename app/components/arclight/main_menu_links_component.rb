# frozen_string_literal: true

module Arclight
  # Render the Repositories and Collections links in the masthead
  class MainMenuLinksComponent < Blacklight::Component
    delegate :arclight_engine, :collection_active?, :on_repositories_index?, to: :helpers

    def collection_active_class
      'active' if collection_active?
    end

    # the Repositories menu item is only active on the Repositories index page
    def repositories_active_class
      'active' if on_repositories_index?
    end
  end
end
