# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Search history' do
  it 'renders the search history page' do
    visit blacklight.search_history_path
    expect(page).to have_css 'h2', text: 'You have no search history'
  end
end
