# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Collections page' do
  before { visit arclight_engine.collections_path }

  # A component whose level of description is "collection" is still a component,
  # not a finding aid's top-level document. See https://github.com/projectblacklight/arclight/issues/1655
  it 'lists top-level documents but not components whose level is "collection"' do
    within '#documents' do
      expect(page).to have_link 'Nested Collection Level Test Papers, 1950-1960'
      expect(page).to have_no_link 'Inner Collection Level Component'
    end
  end

  it 'shows a removable "Show › Collections" constraint' do
    expect(page).to have_title 'Show: Collections - Arclight Search Results'

    within '.constraints-container, #appliedParams' do
      expect(page).to have_css '.filter-name', text: 'Show'
      expect(page).to have_css '.filter-value', text: 'Collections'
      click_on 'Remove constraint Show: Collections'
    end

    expect(page).to have_no_css '.applied-filter'
  end
end
