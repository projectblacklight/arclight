# frozen_string_literal: true

module Arclight
  # Display a single document in the collection hierarchy
  class DocumentCollectionHierarchyComponent < Arclight::SearchResultComponent
    # @param [Blacklight::DocumentPresenter] document
    # @param [Arclight::HierarchyTarget] target determines which element to highlight
    #   and which elements to expand
    def initialize(document: nil, target: nil, blacklight_config: nil, **)
      super(document: document, **)
      @target = target
      @blacklight_config = blacklight_config
    end

    attr_reader :blacklight_config

    def classes
      super - ['row'] + ['al-collection-context', ('al-hierarchy-highlight' if current_target?)].compact
    end

    # we want to eager-load this document's children if we're in the
    # target document's component hierarchy
    def show_expanded?
      within_original_tree?
    end

    # @return [Integer] the targeted index for this level of the hierarchy
    def target_index
      return -1 unless within_original_tree?

      target.index_within(@document)
    end

    private

    # We're in the targeted document's original tree if this document is
    # one of the target's ancestors.
    def within_original_tree?
      target&.ancestor?(@document) || false
    end

    def current_target?
      target&.target?(@document) || false
    end

    def online_status
      render online_status_component.new(document: @document)
    end

    def online_status_component
      blacklight_config.show.online_status_component || Arclight::OnlineStatusIndicatorComponent
    end

    attr_reader :target
  end
end
