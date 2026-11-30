# frozen_string_literal: true

module Arclight
  # Labels the value of the "collections" filter (see Arclight::Catalog), so its
  # constraint reads "Show › Collections" in the current locale
  class CollectionsFilterItemPresenter < Blacklight::FacetItemPresenter
    # The filter has a single value ('only'), so the label doesn't depend on it.
    # Look up a label per value if more are added.
    def label
      I18n.t('arclight.routes.collections')
    end
  end
end
