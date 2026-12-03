# frozen_string_literal: true

module Arclight
  ##
  # A module to add EAD to HTML transformation rules for Arclight
  module EadFormatHelpers
    extend ActiveSupport::Concern

    def render_html_tags(args)
      values = Array(args[:value])
      values.map! do |value|
        ead_to_html_transformer.transform(value)
      end
      values.map! { |value| wrap_in_paragraph(value) } if values.count > 1
      safe_join(values.map(&:html_safe))
    end

    private

    # @return [Arclight::EadToHtmlTransformer]
    def ead_to_html_transformer
      Arclight::EadToHtmlTransformer.new
    end

    def wrap_in_paragraph(value)
      if value.start_with?('<')
        value
      else
        content_tag(:p, value)
      end
    end
  end
end
