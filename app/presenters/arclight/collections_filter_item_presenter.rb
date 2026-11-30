# frozen_string_literal: true

module Arclight
  # Labels the value of the "collections" filter (see Arclight::Catalog), so its
  # constraint reads "Show › Collections" in the current locale
  class CollectionsFilterItemPresenter < Blacklight::FacetItemPresenter
    def label
      I18n.t('arclight.routes.collections')
    end
  end
end
