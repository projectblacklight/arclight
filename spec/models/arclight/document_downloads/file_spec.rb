# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::DocumentDownloads::File do
  subject(:file) { described_class.new(type: 'pdf', data: data, document: document) }

  let(:document) do
    SolrDocument.new(
      id: 'abc123',
      userestrict_html_tesm: ['The Terms of the Collection'],
      level_ssm: ['collection'],
      ref_ssm: ['http://example.com/finding-aid.pdf'] # This field does not typically hold URLs, but for test purposes..
    )
  end
  let(:data) { { 'href' => 'http://example.com/sample.pdf', 'size' => '1.23MB' } }

  describe '#type' do
    it 'returns the configured type' do
      expect(file.type).to eq 'pdf'
    end
  end

  describe '#size' do
    it 'returns the configured size' do
      expect(file.size).to eq '1.23MB'
    end

    context 'when a size_accessor is provided' do
      before do
        allow(document).to receive(:finding_aid_size).and_return('42GB')
      end

      let(:data) { { 'size_accessor' => 'finding_aid_size', 'href' => 'http://example.com/finding-aid.pdf' } }

      it 'gets the value of the accessor from the document' do
        expect(file.size).to eq '42GB'
      end
    end
  end

  describe '#href' do
    it 'returns the configured href' do
      expect(file.href).to eq 'http://example.com/sample.pdf'
    end

    context 'when a template is provided' do
      before do
        allow(document).to receive(:repository_config).and_return(
          Arclight::Repository.new(slug: 'the-repo-id')
        )
      end

      let(:data) do
        {
          'size' => '1.23MB',
          'template' => 'http://example.com/%<repository_id>s/%<level>s/%<terms>s/download.pdf'
        }
      end

      it 'interpolates custom mappings' do
        expect(file.href).to include '/the-repo-id/'
      end

      it 'interpolates requested accessors from the solr document' do
        expect(file.href).to include '/collection/'
      end

      it 'escapes values from the document for usage in a URL' do
        expect(file.href).to include '/The+Terms+of+the+Collection/'
      end

      context 'when the document value returns a URL' do
        let(:data) { { 'size' => '1.23MB', 'template' => '%<reference>s' } }

        it 'is not escaped' do
          expect(file.href).to eq 'http://example.com/finding-aid.pdf'
        end
      end
    end
  end
end
