# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Masthead links' do
  describe 'collection link' do
    it 'opens an ungrouped collections browse page' do
      visit '/'

      within '.al-masthead' do
        click_on 'Collections'
      end

      within '.result-type-group' do
        expect(page).to have_css 'a.active', text: 'All results'
      end
      expect(page).to have_css '#documents .document'
      expect(page).to have_no_css '.al-grouped-results'
    end

    it 'is not active when collection search is not activated' do
      visit search_catalog_path q: 'a brief', search_field: 'keyword'
      within '.al-masthead' do
        expect(page).to have_no_css 'li.nav-item.active', text: 'Collections'
      end
    end

    it 'is active when collection search is activated' do
      visit search_catalog_path f: { collections: ['only'] }, search_field: 'keyword'
      within '.al-masthead' do
        expect(page).to have_css 'li.nav-item.active', text: 'Collections'
      end
    end
  end
end
