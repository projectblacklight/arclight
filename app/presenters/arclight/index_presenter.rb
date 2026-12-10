# frozen_string_literal: true

module Arclight
  # Custom presentation methods for index partials
  class IndexPresenter < Blacklight::IndexPresenter
    def label(*)
      heading
    end

    def heading
      return document.plain_normalized_title unless view_context.formats.include?(:html)

      document.normalized_title
    end
  end
end
