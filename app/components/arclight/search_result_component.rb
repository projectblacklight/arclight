# frozen_string_literal: true

module Arclight
  # Render a document for a search result; this works with
  # both the compact and list views for grouped or ungrouped
  # results.
  class SearchResultComponent < Blacklight::DocumentComponent
    attr_reader :document

    def compact?
      presenter.view_config.key.to_s == 'compact'
    end

    def icon
      helpers.blacklight_icon icon_name
    end

    # Determine which icon to show based on the document's level
    def icon_name
      case @document.level&.downcase
      when 'collection'
        'collection'
      when 'file'
        'file'
      when 'series', 'subseries'
        'folder'
      else
        'container'
      end
    end
  end
end
