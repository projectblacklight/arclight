# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::SearchResultsHeaderComponent, type: :component do
  let(:view_context) { vc_test_controller.view_context }
  let(:rendered) { Capybara::Node::Simple.new(described_class.new.render_in(view_context)) }
  let(:search_state) { Blacklight::SearchState.new(params, CatalogController.blacklight_config) }
  let(:params) { {} }

  before do
    allow(view_context).to receive(:search_state).and_return(search_state)
  end

  it 'renders the breadcrumbs' do
    expect(rendered).to have_css('nav.al-search-breadcrumb')
  end

  describe '#header_text' do
    context 'when searching within a repository' do
      let(:params) { { 'f' => { 'repository' => ['My Repository'] } } }

      it 'renders the repository heading' do
        expect(rendered).to have_css('h1.top-content-title', exact_text: 'Collections : [My Repository]')
      end
    end

    context 'when searching all collections' do
      let(:params) { { 'f' => { 'level' => ['Collection'] } } }

      it 'renders the collections heading' do
        expect(rendered).to have_css('h1.top-content-title', exact_text: 'Collections')
      end
    end

    context 'with any other search' do
      it 'renders the default search heading' do
        expect(rendered).to have_css('h1.top-content-title', exact_text: 'Search')
      end
    end
  end
end
