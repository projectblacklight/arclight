# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Relevance sort without a query' do
  let(:collection) { 'Alpha Omega Alpha Archives, 1894-1992' }

  it 'lists a collection and its components in the order they appear in the finding aid' do
    visit search_catalog_path(f: { collection: [collection] })

    titles = all('#documents article .document-title-heading a').map(&:text)
    expect(titles.first(4)).to eq [
      'Alpha Omega Alpha Archives, 1894-1992',
      'Series I: Administrative Records, 1902-1976, bulk 1975-1976',
      '"A brief account of the origin of the Alpha Omega Alpha Honorary Fraternity" - William W. Root, n.d., ca. 1967',
      'Statements of purpose, c.1902'
    ]
  end

  it 'lists each collection\'s components in finding aid order when grouped' do
    visit search_catalog_path(f: { collection: [collection] }, group: 'true')

    titles = all('.grouped-documents article .document-title-heading a').map(&:text)
    expect(titles).to eq [
      'Series I: Administrative Records, 1902-1976, bulk 1975-1976',
      '"A brief account of the origin of the Alpha Omega Alpha Honorary Fraternity" - William W. Root, n.d., ca. 1967',
      'Statements of purpose, c.1902'
    ]
  end
end
