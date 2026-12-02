# frozen_string_literal: true

module Arclight
  # Render a collection document for a
  # grouped search result view
  class GroupComponent < Blacklight::Document::GroupComponent
    def compact?
      helpers.document_index_view_type.to_s == 'compact'
    end

    def document
      @document ||= @group.docs.first.collection
    end

    def presenter
      @presenter ||= Arclight::ShowPresenter.new(document, helpers).with_field_group('group_header_field')
    end

    def search_within_collection_url
      # Explicitly turn off grouping, since results may be grouped by default
      params = helpers.search_state.params_for_search.merge('group' => 'false').except('page')
      search_catalog_path(params.deep_merge(f: { collection: [document.collection_name] }))
    end
  end
end
