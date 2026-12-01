# frozen_string_literal: true

module Arclight
  ##
  # Customized Search Behavior for Arclight
  module SearchBehavior
    extend ActiveSupport::Concern

    included do
      self.default_processor_chain += %i[
        add_highlighting
        add_grouping
        add_group_sort
        add_hierarchy_behavior
      ]
    end

    # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity
    def add_hierarchy_behavior(solr_parameters)
      return unless search_state.controller&.action_name == 'hierarchy'

      solr_parameters[:fq] ||= []
      solr_parameters[:fq] << "_nest_parent_:#{blacklight_params[:id]}"
      solr_parameters[:rows] = blacklight_params[:per_page]&.to_i || blacklight_params[:limit]&.to_i || 999_999_999
      solr_parameters[:start] = blacklight_params[:offset] if blacklight_params[:offset]
      solr_parameters[:sort] = 'sort_isi asc'
      solr_parameters[:facet] = false
      # The default fl includes `collection:[subquery]`, which runs a separate
      # Solr subquery to look up the parent collection for every returned
      # component (this can be slow). The hierarchy view does not use the collection
      # subquery, so drop it here and return stored fields.
      solr_parameters[:fl] = '*'
    end
    # rubocop:enable Metrics/AbcSize, Metrics/CyclomaticComplexity

    ##
    # Add highlighting
    def add_highlighting(solr_params)
      solr_params['hl'] = true
      solr_params['hl.fl'] = CatalogController.blacklight_config.highlight_field
      solr_params['hl.snippets'] = 3
      solr_params
    end

    ##
    # Adds grouping parameters for Solr if enabled
    def add_grouping(solr_params)
      solr_params.merge!(Arclight::Engine.config.catalog_controller_group_query_params) if blacklight_params[:group] == 'true'

      solr_params
    end

    # Puts a collection's components in the order they appear in its finding aid (sort_isi),
    # with the collection itself (sort_isi 0) last, since grouped results show it separately.
    COMPONENT_ORDER_GROUP_SORT = 'map(sort_isi,0,0,2147483647) asc'

    ##
    # When grouped results are sorted by relevance but there's no query to score them by,
    # list each collection's matching components in component order rather than by title.
    def add_group_sort(solr_params)
      return solr_params unless solr_params[:group] && relevance_sort_without_query?(solr_params)

      solr_params['group.sort'] = COMPONENT_ORDER_GROUP_SORT
      solr_params
    end

    private

    def relevance_sort_without_query?(solr_params)
      solr_params[:sort].to_s.start_with?('score') &&
        search_state.query_param.blank? &&
        search_state.clause_params.blank?
    end
  end
end
