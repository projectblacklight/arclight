# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::GroupedResults do
  describe '.grouped?' do
    subject(:grouped) { described_class.grouped?(search_state) }

    let(:params) { { q: 'alpha' } }
    let(:action_name) { 'index' }
    let(:request) { ActionDispatch::TestRequest.create }
    let(:controller) { CatalogController.new }
    let(:search_state) { Blacklight::SearchState.new(params, CatalogController.blacklight_config, controller) }

    before do
      controller.request = request
      allow(controller).to receive(:action_name).and_return(action_name)
    end

    context 'when the user chose grouped results' do
      let(:params) { { q: 'alpha', group: 'true', f: { collection: ['Alpha Omega Alpha Archives, 1894-1992'] } } }

      it { is_expected.to be true }
    end

    context 'when the user chose all results' do
      let(:params) { { q: 'alpha', group: 'false' } }

      it { is_expected.to be false }
    end

    context 'when the user has not chosen' do
      it 'groups by default' do
        expect(grouped).to be true
      end
    end

    context 'when the search is limited to a collection' do
      let(:params) { { q: 'alpha', f: { collection: ['Alpha Omega Alpha Archives, 1894-1992'] } } }

      it { is_expected.to be false }
    end

    context 'when grouping by default is turned off' do
      around do |example|
        original = Arclight::Engine.config.default_grouped_results
        Arclight::Engine.config.default_grouped_results = false
        example.run
      ensure
        Arclight::Engine.config.default_grouped_results = original
      end

      it { is_expected.to be false }
    end

    context 'when the action is not the search results page' do
      let(:action_name) { 'hierarchy' }

      it { is_expected.to be false }
    end

    context 'when the page lists bookmarks' do
      let(:controller) { BookmarksController.new }

      it { is_expected.to be false }
    end

    context 'when the request accepts any format' do
      let(:request) { ActionDispatch::TestRequest.create('HTTP_ACCEPT' => '*/*') }

      it { is_expected.to be true }
    end

    context 'when the request is not for HTML' do
      before { request.format = :json }

      it { is_expected.to be false }
    end
  end
end
