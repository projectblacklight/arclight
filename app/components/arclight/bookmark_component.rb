# frozen_string_literal: true

module Arclight
  # A component to render a bookmark button for a document
  class BookmarkComponent < Blacklight::Document::BookmarkComponent
    delegate :current_or_guest_user, :blacklight_icon, to: :helpers
    attr_accessor :document

    # @param [Symbol] state either :present or :absent
    # @return [ActiveSupport::SafeBuffer] the bookmark icon with a visually hidden label
    def bookmark_label(state)
      safe_join([blacklight_icon(:bookmark), tag.span(t(state, scope: 'blacklight.search.bookmarks'), class: 'sr-only visually-hidden')])
    end

    # @return [ActiveSupport::SafeBuffer] the label for the current state of the bookmark
    def checkbox_label
      bookmark_label(bookmarked? ? :present : :absent)
    end

    # The checkbox_submit javascript swaps in these labels when the bookmark is toggled.
    # The labels are converted to plain strings so they're escaped in the data attributes.
    def form_data
      {
        'doc-id' => document.id,
        present: bookmark_label(:present).to_str,
        absent: bookmark_label(:absent).to_str,
        inprogress: t('blacklight.search.bookmarks.inprogress')
      }
    end

    def toggle_id
      "bookmark_toggle_#{document.id.to_s.parameterize}"
    end
  end
end
