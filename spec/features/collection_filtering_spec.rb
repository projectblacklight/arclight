# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Collection filtering' do
  context 'when in a search result filtered by collection' do
    it 'has the a select input with the "this collection" option selected' do
      visit search_catalog_path(f: { collection: ['Alpha Omega Alpha Archives, 1894-1992'] })

      within 'form.search-query-form' do
        expect(page).to have_select('Search', selected: 'this collection')
      end
    end

    it 'clears the collection filter when "all collections" is selected' do
      visit search_catalog_path(q: 'File', f: { collection: ['Alpha Omega Alpha Archives, 1894-1992'] })

      expect(page).to have_css('.constraint-value .filter-value', text: 'Alpha Omega Alpha Archives, 1894-1992')

      select 'all collections', from: 'Search within'

      click_on 'Search'

      expect(page).to have_no_css('.constraint-value .filter-value', text: 'Alpha Omega Alpha Archives, 1894-1992')
      within '.al-grouped-results' do
        expect(page).to have_css('.al-grouped-title-bar', minimum: 2) # results from more than one collection
      end
    end
  end

  context 'when in a search result not filtered by collection' do
    it 'has the a select input with the "this collection" option disabled' do
      visit search_catalog_path(q: 'File')

      within 'form.search-query-form' do
        expect(page).to have_css('#within_collection option[disabled]', text: 'this collection')
      end
    end
  end

  context 'when on a record view' do
    it 'has the a select input with the "this collection" option selected' do
      visit solr_document_path('lc0100_aspace_327a75c226d44aa1a769edb4d2f13c6e')

      within 'form.search-query-form' do
        expect(page).to have_select('Search', selected: 'this collection')
      end
    end

    it 'searches within the collection context by default' do
      visit solr_document_path('aoa271_aspace_dba76dab6f750f31aa5fc73e5402e71d')

      fill_in 'q', with: 'File'
      click_on 'Search'

      expect(page).to have_css('.constraint-value .filter-value', text: 'Alpha Omega Alpha Archives, 1894-1992')
      expect(page).to have_css('.al-document-listings .document', count: 2) # has results
    end

    it 'allows the user to choose to search all collections' do
      visit solr_document_path('aoa271_aspace_dba76dab6f750f31aa5fc73e5402e71d')

      select 'all collections', from: 'Search within'
      fill_in 'q', with: 'File'
      click_on 'Search'

      expect(page).to have_no_css('.constraint-value .filter-value', text: 'Alpha Omega Alpha Archives, 1894-1992')
      within '.al-grouped-results' do
        expect(page).to have_css('.al-grouped-title-bar', minimum: 2) # results from more than one collection
      end
    end
  end
end
