# frozen_string_literal: true

module Arclight
  # Render an oembed viewer for a document
  class OembedViewerComponent < ViewComponent::Base
    with_collection_parameter :resource

    def initialize(resource:, document:, depth: 0, label: nil)
      super()

      @resource = resource
      @document = document
      @depth = depth
      @label = label || resource.label
    end
  end
end
