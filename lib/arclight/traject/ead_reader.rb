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

        normalizer = settings['whitespace_normalizer'].constantize
        super do |doc|
          doc = normalizer.new(doc).normalize
          doc.remove_namespaces!
          yield doc
        end
      end
    end
  end
end
