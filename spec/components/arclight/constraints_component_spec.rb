# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::ConstraintsComponent, type: :component do
  subject(:component) { described_class.new(search_state: search_state) }

  let(:search_state) { Blacklight::SearchState.new(params, CatalogController.blacklight_config) }

  describe '#repository' do
    context 'when one repository is filtered on' do
      let(:params) { { f: { repository: ['My Repository'] } } }

      it 'returns that repository' do
        expect(component.repository.name).to eq 'My Repository'
      end
    end

    context 'when more than one repository is filtered on' do
      let(:params) { { f: { repository: ['My Repository', 'Repository with no request types'] } } }

      it 'returns nil' do
        expect(component.repository).to be_nil
      end
    end

    context 'when no repository is filtered on' do
      let(:params) { {} }

      it 'returns nil' do
        expect(component.repository).to be_nil
      end
    end
  end

  context 'when rendered with a search state other than the current request' do
    let(:params) { { f: { repository: ['My Repository'] } } }

    before do
      with_request_url '/catalog' do
        render_inline(component)
      end
    end

    it 'shows the repository card for the given search state' do
      expect(page).to have_css '.al-repository-card', text: 'My Repository'
    end
  end
end
