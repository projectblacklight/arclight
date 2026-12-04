# frozen_string_literal: true

require 'spec_helper'
require 'arclight/normalized_whitespace'
require 'arclight/traject/ead_reader'

RSpec.describe Arclight::NormalizedWhitespace do
  describe '#normalize' do
    subject(:normalized) { described_class.new(document).normalize }

    let(:document) { Nokogiri::XML(source_xml) }
    let(:namespaces) { { 'ead' => 'urn:isbn:1-931666-22-9' } }
    let(:source_xml) do
      <<~XML
        <ead xmlns="urn:isbn:1-931666-22-9">
          <eadheader><eadid>test</eadid></eadheader>
          <archdesc level="collection">
            <did><unittitle>Collection
              title</unittitle></did>
            <scopecontent><p>A <emph render="italic">formatted</emph>  note.</p></scopecontent>
            <dao title="An  object" href="https://example.com/object">
              <daodesc><p>A digital
                object</p></daodesc>
            </dao>
            <dsc><c id="series" level="series">
              <did><unittitle>Series
                title</unittitle></did>
            </c></dsc>
          </archdesc>
        </ead>
      XML
    end

    it 'collapses source whitespace throughout the document' do
      expect(normalized).to be_a Nokogiri::XML::Document
      expect(normalized.at_xpath('//ead:unittitle', namespaces).text).to eq 'Collection title'
      expect(normalized.at_xpath('//ead:c/ead:did/ead:unittitle', namespaces).text).to eq 'Series title'
      expect(normalized.at_xpath('//ead:dao', namespaces)['title']).to eq 'An object'
      expect(normalized.at_xpath('//ead:daodesc/ead:p', namespaces).text).to eq 'A digital object'
    end

    it 'preserves EAD markup, namespaces, and spaces around inline elements' do
      paragraph = normalized.at_xpath('//ead:scopecontent/ead:p', namespaces)
      expect(paragraph.text).to eq 'A formatted note.'
      expect(paragraph.children.map(&:name)).to eq %w[text emph text]
      expect(paragraph.element_children.first['render']).to eq 'italic'
      expect(normalized.root.namespace.href).to eq 'urn:isbn:1-931666-22-9'
    end
  end
end
