# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Search Breadcrumb' do
  context 'when on regular search results' do
    it do
      visit search_catalog_path q: 'a brief', search_field: 'keyword'
      within '.al-search-breadcrumb' do
        expect(page).to have_link 'Home'
        expect(page).to have_text 'Search results'
      end
    end

    it do
      visit search_catalog_path f: { collections: ['only'] }, search_field: 'keyword'
      within '.al-search-breadcrumb' do
        expect(page).to have_link 'Home'
        expect(page).to have_text 'Collections'
      end
    end
  end
end
