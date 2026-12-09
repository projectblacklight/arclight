# frozen_string_literal: true

module Arclight
  ##
  # A utility class to normalize dates by joining every `unitdate` exactly as entered,
  # in document order, labeling bulk dates. e.g., "1990-2000, bulk 1990-1999"
  # @see http://www2.archivists.org/standards/DACS/part_I/chapter_2/4_date
  class NormalizedDate
    # @param [Enumerable<Nokogiri::XML::Element>] unitdates the `unitdate` elements, in document order
    def initialize(unitdates)
      @unitdates = unitdates
    end

    # @return [String] the normalized date
    def to_s
      unitdates.filter_map { |unitdate| label(unitdate) }.join(', ').presence
    end

    private

    attr_reader :unitdates

    def label(unitdate)
      text = unitdate.text.strip
      return if text.empty?

      unitdate['type'] == 'bulk' ? "bulk #{text}" : text
    end
  end
end
