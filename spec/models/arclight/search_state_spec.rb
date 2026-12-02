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
end
