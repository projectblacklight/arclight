# frozen_string_literal: true

module Arclight
  ##
  # Decides whether search results should be grouped by collection.
  #
  # An explicit `group` param ('true' or 'false') always wins. Otherwise, HTML search
  # results are grouped when Arclight::Engine.config.default_grouped_results is enabled,
  # unless the search is limited to a collection (e.g. a "This Collection" search) or
  # the page lists bookmarks (BookmarksController inherits CatalogController#index).
  module GroupedResults
    def self.grouped?(search_state)
      case search_state.params[:group]
      when 'true' then true
      when 'false' then false
      else default_grouped?(search_state)
      end
    end

    def self.default_grouped?(search_state)
      controller = search_state.controller

      Arclight::Engine.config.default_grouped_results &&
        controller&.action_name == 'index' &&
        !controller.is_a?(Blacklight::Bookmarks) &&
        html_request?(controller.request) &&
        search_state.params.dig(:f, :collection).blank?
    end

    # Requests that accept any format (e.g. Accept: */*) are rendered as HTML
    def self.html_request?(request)
      format = request&.format
      format.present? && (format.html? || format == Mime::ALL)
    end
    private_class_method :default_grouped?, :html_request?
  end
end
