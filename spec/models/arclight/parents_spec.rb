# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::Parents do
  let(:document) do
    SolrDocument.new(
      parent_ids_ssim: %w[abc123 abc123_def abc123_ghi],
      parent_unittitles_ssm: %w[ABC123 DEF GHI],
      ead_ssi: 'abc123',
      _root_: 'abc123'
    )
  end

  let(:dot_eadid_doc) do
    SolrDocument.new(
      parent_ids_ssim: %w[abc123-xml abc123-xml_def abc123-xml_ghi],
      parent_unittitles_ssm: %w[ABC123 DEF GHI],
      ead_ssi: 'abc123.xml'
    )
  end

  let(:empty_document) { SolrDocument.new }
  let(:good_instance) { described_class.from_solr_document(document) }
  let(:dot_eadid_instance) { described_class.from_solr_document(dot_eadid_doc) }

  describe '.from_solr_document' do
    context 'with good data' do
      it 'returns an instance of itself' do
        expect(good_instance).to be_an described_class
      end

      it 'values are appropriately set' do
        expect(good_instance.ids).to eq %w[abc123 abc123_def abc123_ghi]
        expect(good_instance.labels).to eq %w[ABC123 DEF GHI]
        expect(good_instance.eadid).to eq 'abc123'
      end

      it 'cleans up the eadid properly by replacing dots with dashes' do
        expect(dot_eadid_instance.eadid).to eq 'abc123-xml'
      end
    end

    context 'with no data' do
      it 'returns an instance of itself' do
        expect(described_class.from_solr_document(empty_document)).to be_an described_class
      end
    end
  end

  describe '#as_parents' do
    context 'with good data' do
      it 'returns an array' do
        expect(good_instance.as_parents).to be_an Array
      end

      it 'the array length equals ids length' do
        expect(good_instance.as_parents.length).to eq good_instance.ids.length
      end

      it 'each item in array is an Arclight::Parent' do
        expect(good_instance.as_parents).to all(be_an(Arclight::Parent))
      end

      it 'pairs ancestor metadata in order from the top-level document to the immediate parent' do
        expect(good_instance.as_parents).to match [
          have_attributes(id: 'abc123', label: 'ABC123', eadid: 'abc123'),
          have_attributes(id: 'abc123_def', label: 'DEF', eadid: 'abc123'),
          have_attributes(id: 'abc123_ghi', label: 'GHI', eadid: 'abc123')
        ]
      end

      it 'marks only the first ancestor as the collection' do
        expect(good_instance.as_parents.map(&:collection?)).to eq [true, false, false]
      end
    end

    context 'with a single ancestor' do
      let(:instance) do
        described_class.new(ids: ['abc123'], labels: ['ABC123'], eadid: 'abc123')
      end

      it 'returns only that ancestor with its metadata' do
        expect(instance.as_parents).to match [
          have_attributes(id: 'abc123', label: 'ABC123', eadid: 'abc123')
        ]
      end
    end

    context 'with no data' do
      it 'returns an empty array' do
        expect(described_class.new(ids: [], labels: [], eadid: '').as_parents).to eq []
      end
    end
  end
end
