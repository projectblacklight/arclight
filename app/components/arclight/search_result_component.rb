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

    # Determine which icon to show based on the document's position (a finding
    # aid's top level) or, for components, its level
    def icon_name
      return 'collection' if @document.collection?

      case @document.level&.downcase
      when 'file'
        'file'
      when 'collection', 'series', 'subseries'
        'folder'
      else
        'container'
      end
    end

    # @return [String] the document id, safe to use in an HTML attribute
    def parameterized_id
      document.id.to_s.parameterize
    end

    # @return [String] the classes for the root element
    def html_class
      classes.flatten.join(' ')
    end

    # @return [String] the document's containers, separated by commas
    def containers
      document.containers.join(', ')
    end

    def containers?
      document.containers.present?
    end

    # @return [Array<Blacklight::FieldPresenter>] the fields configured to display in the collection context
    def collection_context_field_presenters
      presenter.field_presenters.select { |field| field.field_config.collection_context }
    end
  end
end
