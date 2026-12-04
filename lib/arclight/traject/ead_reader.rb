# frozen_string_literal: true

require 'active_support/core_ext/string/inflections'
require 'arclight/normalized_whitespace'

module Arclight
  module Traject
    # Removes namespaces and normalizes source XML whitespace before indexing.
    class EadReader < ::Traject::NokogiriReader
      # Overrides the #each method (which is used for iterating through each Document)
      # @param args
      # @see ::Traject::NokogiriReader#each
      # @see Enumerable#each
      def each(*)
        return to_enum(:each, *) unless block_given?

        super do |doc|
          new_doc = doc.dup
          new_doc.remove_namespaces!
          normalizer = settings.fetch('whitespace_normalizer', 'Arclight::NormalizedWhitespace').constantize
          yield normalizer.new(new_doc).normalize
        end
      end
    end
  end
end
