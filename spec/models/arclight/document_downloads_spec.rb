# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::DocumentDownloads do
  subject(:downloads) { described_class.new(document) }

  let(:document) do
    SolrDocument.new(
      id: 'abc123',
      unitid_ssm: ['sample_unitid'],
      level_ssm: ['collection']
    )
  end

  describe '#files' do
    it 'returns an array of Arclight::DocumentDownloads::File objects' do
      expect(downloads.files.length).to eq 2
      expect(downloads.files).to be_all(Arclight::DocumentDownloads::File)
    end

    context 'when downloads are disabled for the document' do
      let(:document) do
        SolrDocument.new(
          id: 'abc123',
          unitid_ssm: ['not_a_real_unitid']
        )
      end

      it 'returns an empty array' do
        described_class.instance_variable_set(:@config, nil)
        expect(downloads.files).to eq []
      end
    end
  end

  describe '.config' do
    context 'when the downloads config. file cannot be read' do
      before do
        described_class.instance_variable_set(:@config, nil)
        allow(described_class).to receive(:config_filename).and_return('non-existent')
      end

      after do
        described_class.instance_variable_set(:@config, nil)
        allow(described_class).to receive(:config_filename).and_call_original
      end

      it 'returns empty configuration values' do
        expect(described_class.config).to eq({})
      end
    end
  end
end
