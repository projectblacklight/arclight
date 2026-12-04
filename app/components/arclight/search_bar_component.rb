# frozen_string_literal: true

module Arclight
  # Override Blacklight's SearchBarComponent to add a dropdown for choosing
  # the context of the search (within "this collection" or "all collections").
  # If a collection has not been chosen, it displays a dropdown with only "all collections"
  # as the only selectable option.
  class SearchBarComponent < Blacklight::SearchBarComponent
    def initialize(**kwargs)
      super

      @kwargs = kwargs
    end

    def within_collection_options
      value = collection_name || 'none-selected'
      options_for_select(
        [
          [t('arclight.within_collection_dropdown.all_collections'), ''],
          [t('arclight.within_collection_dropdown.this_collection'), value]
        ],
        selected: collection_name,
        disabled: 'none-selected'
      )
    end

    # Renders the "within collection" dropdown. This is the counterpart to
    # #params_without_collection: that method removes the collection filter
    # from the hidden search parameters Blacklight renders by default, and this
    # select adds it back (as f[collection][]) when a collection is chosen.
    # Without a chosen collection the select has no name, so it isn't submitted.
    # TODO: Support the inclusive collection facet (f_inclusive[collection][])
    # that advanced search produces.
    def within_collection_select
      select_tag(('f[collection][]' if collection_name.present?), within_collection_options,
                 id: 'within_collection', class: 'form-select search-field rounded-end')
    end

    # The collection filter is rendered by #within_collection_select,
    # so leave it out of the hidden search parameters
    def params_without_collection
      @params.merge(f: (@params[:f] || {}).except(:collection))
    end

    # TODO: Stop using helpers.current_context_document once
    # https://github.com/projectblacklight/blacklight/pull/3990 is released.
    def collection_name
      @collection_name ||= Array(@params.dig(:f, :collection)).reject(&:empty?).first ||
                           helpers.current_context_document&.collection_name
    end
  end
end
