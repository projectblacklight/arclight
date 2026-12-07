# frozen_string_literal: true

require 'nokogiri'

module Arclight
  # Collapses XML whitespace (space, tab, CR, LF), preserving Unicode whitespace.
  # Implementations configured via whitespace_normalizer must accept a Nokogiri
  # document in #initialize and return a Nokogiri document from #normalize.
  class NormalizedWhitespace
    def initialize(document)
      @document = document
    end

    def normalize
      xml = @document.to_xml(save_with: Nokogiri::XML::Node::SaveOptions::AS_XML)
      Nokogiri::XML(xml.gsub(/[ \t\r\n]+/, ' '))
    end
  end
end
