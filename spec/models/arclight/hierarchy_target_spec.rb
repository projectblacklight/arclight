# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::HierarchyTarget do
  subject(:target) { described_class.new(document: document, repository: repository) }

  let(:document) do
    SolrDocument.new(id: 'abc123_ghi', parent_ids_ssim: %w[abc123 abc123_def], sort_isi: 42)
  end
  let(:repository) { instance_double(Blacklight::Solr::Repository) }

  describe '.find' do
    before { allow(repository).to receive(:search).and_return(response) }

    context 'when a document has the id' do
      let(:response) { instance_double(Blacklight::Solr::Response, documents: [document]) }

      it 'wraps the document, requesting only the fields the hierarchy needs' do
        expect(described_class.find('abc123_ghi', repository: repository).document).to eq document
        expect(repository).to have_received(:search).with(
          params: hash_including(fq: ['{!term f=id}abc123_ghi'], fl: 'id,parent_ids_ssim,sort_isi')
        )
      end
    end

    context 'when no document has the id' do
      let(:response) { instance_double(Blacklight::Solr::Response, documents: []) }

      it 'is nil' do
        expect(described_class.find('missing', repository: repository)).to be_nil
      end
    end
  end

  describe '#target?' do
    it 'is true for the targeted document' do
      expect(target.target?(SolrDocument.new(id: 'abc123_ghi'))).to be true
    end

    it 'is false for other documents' do
      expect(target.target?(SolrDocument.new(id: 'abc123_def'))).to be false
    end
  end

  describe '#ancestor?' do
    it 'is true for ancestors of the targeted document' do
      expect(target.ancestor?(SolrDocument.new(id: 'abc123'))).to be true
      expect(target.ancestor?(SolrDocument.new(id: 'abc123_def'))).to be true
    end

    it 'is false for the targeted document and unrelated documents' do
      expect(target.ancestor?(SolrDocument.new(id: 'abc123_ghi'))).to be false
      expect(target.ancestor?(SolrDocument.new(id: 'abc123_xyz'))).to be false
    end
  end

  describe '#index_within' do
    let(:response) { instance_double(Blacklight::Solr::Response, total: 7) }

    # 7 children sort at or before the target: the child containing (or being) it, and the 6 before that one
    it 'is the position of the child that contains the targeted document' do
      allow(repository).to receive(:search).and_return(response)

      expect(target.index_within(SolrDocument.new(id: 'abc123_def'))).to eq 6
      expect(repository).to have_received(:search).with(
        params: hash_including(fq: ['{!term f=_nest_parent_}abc123_def', 'sort_isi:[* TO 42]'], rows: 0)
      )
    end

    it 'is -1 for documents that are not ancestors of the target' do
      expect(target.index_within(SolrDocument.new(id: 'abc123_xyz'))).to eq(-1)
    end
  end
end
