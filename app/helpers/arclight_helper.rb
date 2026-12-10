# frozen_string_literal: true

##
# Generic Helpers used in Arclight
module ArclightHelper
  include Arclight::EadFormatHelpers
  include Arclight::FieldConfigHelpers
  include Blacklight::LayoutHelperBehavior

  def repository_collections_path(repository)
    search_action_url(
      f: {
        repository: [repository.name],
        collections: ['only']
      }
    )
  end

  # Returns the i18n-ed string to be used as the h1 in search results
  # @deprecated Use Arclight::SearchResultsHeaderComponent#header_text instead
  def search_results_header_text
    if (repo = search_state.repository_faceted_on).present?
      t('arclight.search.repository_header', repository: repo.name)
    elsif search_state.collection_active?
      t('arclight.search.collections_header')
    else
      t('blacklight.search.header')
    end
  end
  Arclight.deprecation.deprecate_methods(self, search_results_header_text: 'Use Arclight::SearchResultsHeaderComponent#header_text instead')

  ##
  # Classes used for customized show page in arclight
  # Overrides Blacklight::LayoutHelperBehavior#show_content_classes
  # @return [String]
  def show_content_classes
    'col-12 col-lg-8 show-document order-2'
  end

  # Overrides Blacklight::LayoutHelperBehavior#show_sidebar_classes
  # @return [String]
  def show_sidebar_classes
    'col-lg-4 order-1 collection-sidebar'
  end

  def on_repositories_index?
    controller_name == 'repositories' && action_name == 'index'
  end

  # Determine which icon to show for a document in the search results header,
  # based on the document's level
  # @deprecated Use Arclight::SearchResultComponent#icon_name instead
  def document_or_parent_icon(document)
    return 'collection' if document.collection?

    case document.level&.downcase
    when 'file'
      'file'
    when 'collection', 'series', 'subseries'
      'folder'
    else
      'container'
    end
  end
  Arclight.deprecation.deprecate_methods(self, document_or_parent_icon: 'Use Arclight::SearchResultComponent#icon_name instead')

  # TODO: This becomes obsolete once https://github.com/projectblacklight/blacklight/pull/3990
  # is released.
  def current_context_document
    @document
  end
end
