# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::SearchResultComponent, type: :component do
  let(:component) { described_class.new(document: presenter) }
  let(:presenter) { instance_double(Blacklight::IndexPresenter, document: document) }

  describe '#icon_name' do
    subject { component.icon_name }

    context 'with a collection' do
      let(:document) { SolrDocument.new(level_ssm: ['collection']) }

      it { is_expected.to eq 'collection' }
    end

    context 'with a subseries' do
      let(:document) { SolrDocument.new(level_ssm: ['subseries']) }

      it { is_expected.to eq 'folder' }
    end

    context 'when there is no level' do
      let(:document) { SolrDocument.new }

      it { is_expected.to eq 'container' }
    end
  end
end
