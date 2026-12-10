# frozen_string_literal: true

module Arclight
  ##
  # Arclight specific methods for the Catalog
  module Catalog
    extend ActiveSupport::Concern

    included do
      self.search_state_class = Arclight::SearchState

      before_action only: :index do
        if (params.dig(:f, :collection) || []).any?(&:blank?)
          params[:f][:collection].compact_blank!
          params[:f].delete(:collection) if params[:f][:collection].blank?
        end
      end

      before_action only: :hierarchy do
        blacklight_config.search_state_fields += %i[id limit offset]
      end

      Blacklight::Configuration.define_field_access :summary_field, Blacklight::Configuration::ShowField
      Blacklight::Configuration.define_field_access :background_field, Blacklight::Configuration::ShowField
      Blacklight::Configuration.define_field_access :related_field, Blacklight::Configuration::ShowField
      Blacklight::Configuration.define_field_access :indexed_terms_field, Blacklight::Configuration::ShowField
      Blacklight::Configuration.define_field_access :administrative_field, Blacklight::Configuration::ShowField
      Blacklight::Configuration.define_field_access :in_person_field, Blacklight::Configuration::ShowField
      Blacklight::Configuration.define_field_access :cite_field, Blacklight::Configuration::ShowField
      Blacklight::Configuration.define_field_access :contact_field, Blacklight::Configuration::ShowField
      Blacklight::Configuration.define_field_access :component_field, Blacklight::Configuration::ShowField
      Blacklight::Configuration.define_field_access :component_indexed_terms_field, Blacklight::Configuration::ShowField
      Blacklight::Configuration.define_field_access :terms_field, Blacklight::Configuration::ShowField
      Blacklight::Configuration.define_field_access :component_terms_field, Blacklight::Configuration::ShowField
      Blacklight::Configuration.define_field_access :group_header_field, Blacklight::Configuration::IndexField

      configure_blacklight { |config| Arclight::Catalog.add_collections_filter(config) }
    end

    # Limits results to finding aids' top-level documents, for the Collections
    # page and repository collection lists. This is based on position in the
    # hierarchy, not on the Level facet: any component can have a level of
    # "collection". Hidden from the facet sidebar, but shown (and removable) as a
    # "Show › Collections" constraint. Both labels come from the locale: the
    # field's from blacklight.search.fields.facet.collections, the value's from
    # Arclight::CollectionsFilterItemPresenter.
    def self.add_collections_filter(config)
      config.add_facet_field 'collections',
                             query: { 'only' => { fq: 'component_level_isim:0' } },
                             item_presenter: Arclight::CollectionsFilterItemPresenter,
                             show: false,
                             include_in_request: false,
                             include_in_advanced_search: false
    end

    def hierarchy
      @response = search_service.search_results
      @hierarchy_target = hierarchy_target
    end

    # Overrides blacklight search state so we can exclude some parameters from being passed into the SearchState
    def search_state
      @search_state ||= search_state_class.new(params.except('hierarchy', 'target_id'), blacklight_config, self)
    end

    private

    # @return [Arclight::HierarchyTarget, nil] the document the hierarchy is being rendered for
    def hierarchy_target
      return if params[:target_id].blank?

      Arclight::HierarchyTarget.find(params[:target_id], repository: blacklight_config.repository)
    end
  end
end
