# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Item breadcrumb' do
  it 'results page shows navigable breadcrumbs' do
    visit search_catalog_path q: 'expansion', search_field: 'all_fields'
    # "Phase II: Expansion"
    within '.document[data-document-id="aoa271_aspace_791e5985d38f40cef215124fd2e240ad"]' do
      within '.breadcrumb-links' do
        expect(page).to have_link 'National Library of Medicine. History of Medicine Division'
        expect(page).to have_link 'Alpha Omega Alpha Archives'
        expect(page).to have_link 'Series I: Administrative Records'
        expect(page).to have_link 'Reports'
        expect(page).to have_link 'Expansion Plan'
        click_on 'Expansion Plan'
      end
    end
    expect(page).to have_css 'h1', text: 'Expansion Plan'
  end

  it 'show page breadcrumbs' do
    visit solr_document_path id: 'aoa271_aspace_e8755922a9336970292ca817983e7139'
    expect(page).to have_css 'li.breadcrumb-item a', count: 5
  end
end
