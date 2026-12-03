# frozen_string_literal: true

module Arclight
  # Render the repository location card as a metadata field
  class RepositoryLocationComponent < Blacklight::MetadataFieldComponent
    def repository
      @field.values.first
    end

    def repository_link
      link_to(repository.name, helpers.arclight_engine.repository_path(repository.slug))
    end
  end
end
