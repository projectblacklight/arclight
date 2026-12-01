# frozen_string_literal: true

require 'arclight/exceptions'
require 'nokogiri'

module Arclight
  ##
  # A utility class to normalize titles, typically by joining
  # the title and date, e.g., "My Title, 1990-2000"
  class NormalizedTitle
    # @param [String] `title` from the `unittitle`
    # @param [String] `date` from the `unitdate`
    def initialize(title, date = nil)
      @title = normalize_title(title) if title.present?
      @date = date.strip if date.present?
    end

    # @return [String] the normalized title/date
    def to_s
      normalize
    end

    private

    attr_reader :title, :date, :default

    # Trim punctuation from the last text node, including inside formatting tags.
    # Traject separates text nodes with spaces, so remove those before commas in plain titles.
    def normalize_title(value)
      return value.gsub(/\s+,/, ',').gsub(/\s*,\s*$/, '').strip unless value.match?(/<[[:alpha:]_][^>]*>/)

      fragment = Nokogiri::XML.fragment(value)
      last_text = fragment.xpath('.//text()').reverse.find { |node| node.text.present? }
      last_text.content = last_text.text.gsub(/\s*,\s*$/, '') if last_text
      fragment.to_html.strip
    end

    def normalize
      result = [title, date].compact.join(', ')
      raise Arclight::Exceptions::TitleNotFound if result.blank?

      result
    end
  end
end
