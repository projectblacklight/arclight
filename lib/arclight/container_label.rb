# frozen_string_literal: true

module Arclight
  ##
  # A utility class to return a label for an EAD <container>, combining its
  # @type with its text, e.g. <container type="box">1</container> = "box 1"
  class ContainerLabel
    # @param [Nokogiri::XML::Node] `node` an EAD <container> element
    def initialize(node)
      @node = node
    end

    # @return [String] the label
    def to_s
      [@node.attribute('type'), @node.text].join(' ').strip
    end
  end
end
