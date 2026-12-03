# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::SearchState do
  subject(:search_state) { described_class.new(params, CatalogController.blacklight_config) }

  describe '#grouped?' do
    context 'when group is active' do
      let(:params) { { 'group' => 'true' } }

      it { is_expected.to be_grouped }
    end

    context 'when not grouped' do
      let(:params) { { 'hello' => 'true' } }

      it { is_expected.not_to be_grouped }
    end
  end

  describe '#collection_active?' do
    context 'with active collection search' do
      let(:params) { { 'f' => { 'level' => ['Collection'] } } }

      it { is_expected.to be_collection_active }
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
