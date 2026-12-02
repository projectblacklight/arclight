# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::MainMenuLinksComponent, type: :component do
  let(:view_context) { vc_test_controller.view_context }
  let(:page) { Capybara::Node::Simple.new(described_class.new.render_in(view_context)) }

  before do
    allow(view_context).to receive_messages(collection_active?: collection_active,
                                            on_repositories_index?: on_repositories_index)
  end

  context 'when on the repositories index' do
    let(:collection_active) { false }
    let(:on_repositories_index) { true }

    it 'marks only the Repositories link active' do
      expect(page).to have_css 'li.nav-item.active', count: 1
      expect(page).to have_css 'li.nav-item.active', text: 'Repositories'
      expect(page).to have_link 'Collections', href: '/collections'
    end
  end

  context 'when the collection filter is active' do
    let(:collection_active) { true }
    let(:on_repositories_index) { false }

    it 'marks only the Collections link active' do
      expect(page).to have_css 'li.nav-item.active', count: 1
      expect(page).to have_css 'li.nav-item.active', text: 'Collections'
      expect(page).to have_link 'Repositories', href: '/repositories'
    end
  end
end
