# frozen_string_literal: true

module Arclight
  # Extend the upstream constraints with breadcrumbs and
  # repository context information
  class ConstraintsComponent < Blacklight::ConstraintsComponent
    def initialize(**kwargs)
      super

      @kwargs = kwargs
    end

    # @return [Arclight::Repository, nil] the repository, when exactly one is applied as a filter
    def repository
      return @repository if defined?(@repository)

      repos = @search_state.filter('repository').values
      @repository = (Arclight::Repository.find_by(name: repos.first) if repos.one?)
    end
  end
end
