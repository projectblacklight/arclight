# frozen_string_literal: true

module Arclight
  # Render a document title for a search result
  class SearchResultTitleComponent < Blacklight::DocumentTitleComponent
    def initialize(compact:, **args)
      @compact = compact
      super(**args)
    end

    def compact?
      @compact
    end

    delegate :document, to: :presenter
    delegate :extent, to: :document

    # @return [String] the document's containers, separated by commas
    def containers
      document.containers.join(', ')
    end

    def containers?
      document.containers.present?
    end
  end
end
