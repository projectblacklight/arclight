# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::GroupToggleComponent, type: :component do
  let(:search_state) do
    Arclight::SearchState.new(params, CatalogController.blacklight_config, vc_test_controller)
  end

  before do
    allow(vc_test_controller).to receive(:search_state).and_return(search_state)
    with_request_url '/catalog' do
      render_inline(described_class.new)
    end
  end

  context 'when not grouped' do
    let(:params) { { 'q' => 'hello', 'page' => '2' } }

    it 'marks "All results" active and links to the grouped search without the page' do
      within '.result-type-group' do
        expect(page).to have_css 'a.active', text: 'All results'
        expect(page).to have_link 'Grouped by collection', href: '/catalog?group=true&q=hello'
        expect(page).to have_no_css 'a.active', text: 'Grouped by collection'
      end
    end
  end

  context 'when grouped' do
    let(:params) { { 'q' => 'hello', 'group' => 'true', 'page' => '2' } }

    it 'marks "Grouped by collection" active and links to the explicitly ungrouped search without the page' do
      within '.result-type-group' do
        expect(page).to have_css 'a.active', text: 'Grouped by collection'
        expect(page).to have_link 'All results', href: '/catalog?group=false&q=hello'
      end
    end
  end
end
