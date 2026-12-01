# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Accessibility', :js do
  # Wait for lazily loaded content (e.g. the collection hierarchy's turbo-frames)
  # so axe checks the page as a reader would see it.
  def wait_for_page_to_settle
    expect(page).to have_no_css 'turbo-frame[busy]'
  end

  # be_axe_clean, plus a check for text that is the same color as its background. axe
  # reports a 1:1 contrast ratio as "needs review" rather than as a violation (in case the
  # text is hidden on purpose), so be_axe_clean alone passes text that can't be seen at all.
  #
  # The language menu comes from the blacklight-locale_picker gem, whose toggle shows the
  # current language ("English") but is labelled "Language" (label-content-name-mismatch).
  matcher :be_accessible do
    match do |page|
      @axe = be_axe_clean.excluding('a[aria-controls="language-dropdown-menu"]')
      @invisible_text = []
      next false unless @axe.matches?(page)

      @invisible_text = @axe.audit(page).results.incomplete
                            .select { |rule| rule.id == :'color-contrast' }
                            .flat_map(&:nodes)
                            .select { |node| node.any.any? { |check| check.message.to_s.include?('1:1 contrast ratio') } }
      @invisible_text.empty?
    end

    failure_message do
      next @axe.failure_message if @invisible_text.empty?

      "Found #{@invisible_text.size} elements with text the same color as its background:\n" +
        @invisible_text.map { |node| "  #{Array(node.target).join(' ')}: #{node.html}" }.join("\n")
    end
  end

  # axe doesn't check the contrast of icons. SVG icons are black unless styled.
  describe 'icons in the dark theme' do
    before do
      visit root_path
      find_by_id('bl-theme-switcher').click
      find("[data-bs-theme-value='dark']").click
    end

    it 'are light on collection and component pages' do
      %w[aoa271 aoa271_aspace_6ea193f778e553ca9ea0d00a3e5a1891].each do |id|
        visit solr_document_path(id)
        expect(page).to have_css '.al-show-breadcrumb .blacklight-icons svg'

        fills = page.evaluate_script(<<~JS)
          [...document.querySelectorAll('main .blacklight-icons svg')]
            .filter((svg) => svg.getBoundingClientRect().width > 0)
            .map((svg) => getComputedStyle(svg).fill)
        JS
        expect(fills).not_to include('rgb(0, 0, 0)')
      end
    end
  end

  %w[light dark].each do |theme|
    context "with the #{theme} theme" do
      before do
        visit root_path
        find_by_id('bl-theme-switcher').click
        find("[data-bs-theme-value='#{theme}']").click
      end

      it 'validates the repositories page' do
        visit arclight_engine.repositories_path
        wait_for_page_to_settle

        expect(page).to be_accessible
      end

      it 'validates the search results page' do
        visit search_catalog_path(q: 'alpha')
        wait_for_page_to_settle
        expect(page).to have_css '.al-document-highlight em' # highlighted search terms
        expect(page).to have_css '.breadcrumb-links a'

        expect(page).to be_accessible
      end

      it 'validates the grouped search results page' do
        visit search_catalog_path(q: 'alpha', group: 'true')
        wait_for_page_to_settle
        expect(page).to have_css '.al-document-highlight em' # highlighted search terms

        expect(page).to be_accessible
      end

      it 'validates a collection page' do
        visit solr_document_path('aoa271')
        wait_for_page_to_settle

        expect(page).to be_accessible
      end

      it 'validates a component page' do
        visit solr_document_path('aoa271_aspace_6ea193f778e553ca9ea0d00a3e5a1891')
        within '#collection-context' do
          expect(page).to have_css '.al-hierarchy-highlight'
        end
        wait_for_page_to_settle

        expect(page).to be_accessible
      end
    end
  end
end
