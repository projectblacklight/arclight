# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ArclightHelper do
  let(:params) { {} }
  let(:search_state) do
    Arclight::SearchState.new(params, CatalogController.blacklight_config)
  end

  before do
    allow(helper).to receive(:search_state).and_return(search_state)
  end

  describe '#on_repositories_index?' do
    before { allow(helper).to receive(:action_name).and_return('index') }

    context 'with repositories index' do
      it do
        allow(helper).to receive(:controller_name).and_return('repositories')
        expect(helper.on_repositories_index?).to be true
      end
    end

    context 'without repositories index' do
      it do
        allow(helper).to receive(:controller_name).and_return('NOT repositories')
        expect(helper.on_repositories_index?).to be false
      end
    end
  end

  describe '#search_results_header_text' do
    before { allow(Arclight.deprecation).to receive(:deprecation_warning) }

    it 'is deprecated' do
      expect(helper.search_results_header_text).to eq 'Search'
      expect(Arclight.deprecation).to have_received(:deprecation_warning).with(:search_results_header_text, anything)
    end
  end

  describe '#document_level_icon' do
    let(:document) { SolrDocument.new(level_ssm: ['collection']) }

    it 'properly assigns the icon' do
      expect(helper.document_level_icon(document)).to eq 'collection'
    end

    context 'when there is no level_ssm' do
      let(:document) { SolrDocument.new }

      it 'gives the default icon' do
        expect(helper.document_level_icon(document)).to eq 'container'
      end
    end
  end

  describe '#document_or_parent_icon' do
    let(:document) { SolrDocument.new(level_ssm: ['collection']) }

    before { allow(Arclight.deprecation).to receive(:deprecation_warning) }

    it 'is a deprecated alias for document_level_icon' do
      expect(helper.document_or_parent_icon(document)).to eq 'collection'
      expect(Arclight.deprecation).to have_received(:deprecation_warning).with(:document_or_parent_icon, anything)
    end
  end
end
