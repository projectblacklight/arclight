# frozen_string_literal: true

require 'active_support/core_ext/string/filters'
require 'nokogiri'

module Arclight
  # Collapses whitespace in source XML before indexing rules extract its values.
  # Implementations configured via whitespace_normalizer must accept a Nokogiri
  # document in #initialize and return a Nokogiri document from #normalize.
  class NormalizedWhitespace
    def initialize(document)
      @document = document
    end

    def normalize
      xml = @document.to_xml(save_with: Nokogiri::XML::Node::SaveOptions::AS_XML)
      Nokogiri::XML(xml.squish)
    end
  end
end
