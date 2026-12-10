# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::SearchState do
  subject(:search_state) { described_class.new(params, CatalogController.blacklight_config) }

  describe '#grouped?' do
    subject(:search_state) { described_class.new(params, CatalogController.blacklight_config, controller) }

    let(:params) { { q: 'alpha' } }
    let(:action_name) { 'index' }
    let(:request) { ActionDispatch::TestRequest.create }
    let(:controller) { CatalogController.new }

    before do
      controller.request = request
      allow(controller).to receive(:action_name).and_return(action_name)
    end

    context 'when the user chose grouped results' do
      let(:params) { { q: 'alpha', group: 'true', f: { collection: ['Alpha Omega Alpha Archives, 1894-1992'] } } }

      it { is_expected.to be_grouped }
    end

    context 'when the user chose all results' do
      let(:params) { { q: 'alpha', group: 'false' } }

      it { is_expected.not_to be_grouped }
    end

    context 'when the user has not chosen' do
      it 'groups by default' do
        expect(search_state).to be_grouped
      end
    end

    context 'when the search is limited to a collection' do
      let(:params) { { q: 'alpha', f: { collection: ['Alpha Omega Alpha Archives, 1894-1992'] } } }

      it { is_expected.not_to be_grouped }
    end

    context 'with an empty collection filter (the "All collections" option)' do
      let(:params) { { q: 'alpha', f: { collection: [''] } } }

      it { is_expected.to be_grouped }
    end

    context 'when the search is limited to top-level documents (the Collections page)' do
      let(:params) { { f: { collections: ['only'] } } }

      it { is_expected.not_to be_grouped }

      context 'when the user chose grouped results' do
        let(:params) { super().merge(group: 'true') }

        it { is_expected.to be_grouped }
      end
    end

    context 'when filtering the Level facet on "Collection"' do
      let(:params) { { f: { level: ['Collection'] } } }

      it { is_expected.to be_grouped }
    end

    context 'when the search is limited to file-level records' do
      let(:params) { { f: { level: ['File'] } } }

      it { is_expected.to be_grouped }
    end

    context 'when grouping by default is turned off' do
      around do |example|
        original = Arclight::Engine.config.default_grouped_results
        Arclight::Engine.config.default_grouped_results = false
        example.run
      ensure
        Arclight::Engine.config.default_grouped_results = original
      end

      it { is_expected.not_to be_grouped }
    end

    context 'when the action is not the search results page' do
      let(:action_name) { 'hierarchy' }

      it { is_expected.not_to be_grouped }
    end

    context 'when the page lists bookmarks' do
      let(:controller) { BookmarksController.new }

      it { is_expected.not_to be_grouped }
    end

    context 'when the request accepts any format' do
      let(:request) { ActionDispatch::TestRequest.create('HTTP_ACCEPT' => '*/*') }

      it { is_expected.to be_grouped }
    end

    context 'when the request is not for HTML' do
      before { request.format = :json }

      it { is_expected.not_to be_grouped }
    end
  end

  describe '#collection_active?' do
    context 'with active collection search' do
      let(:params) { { 'f' => { 'collections' => ['only'] } } }

      it { is_expected.to be_collection_active }
    end

    context 'when filtering the Level facet on "Collection"' do
      let(:params) { { 'f' => { 'level' => ['Collection'] } } }

      it { is_expected.not_to be_collection_active }
    end

    context 'without active collection search' do
      let(:params) { {} }

      it { is_expected.not_to be_collection_active }
    end
  end

  describe '#repository_faceted_on' do
    context 'with a single repository facet' do
      let(:params) { { 'f' => { 'repository' => ['My Repository'] } } }

      it 'returns the repository' do
        expect(search_state.repository_faceted_on).to have_attributes(class: Arclight::Repository, name: 'My Repository')
      end
    end

    context 'with more than one repository facet' do
      let(:params) { { 'f' => { 'repository' => ['My Repository', 'Repository with no request types'] } } }

      it { expect(search_state.repository_faceted_on).to be_nil }
    end

    context 'without a repository facet' do
      let(:params) { {} }

      it { expect(search_state.repository_faceted_on).to be_nil }
    end
  end
end
