# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Search results' do
  describe 'search results' do
    it 'text search works' do
      visit search_catalog_path q: 'a brief', search_field: 'keyword'
      expect(page).to have_css '.index_title', text: /A brief account/
    end

    it 'retains the search query in the search box' do
      visit search_catalog_path q: 'papers', search_field: 'keyword'
      expect(page).to have_css 'input#q[value="papers"]'
    end

    it 'retains the selected search field in the search box' do
      visit search_catalog_path q: 'root', search_field: 'name'
      expect(page).to have_select 'search_field', selected: 'Name'
    end

    it 'renders the expected metadata for a collection' do
      visit search_catalog_path q: '', search_field: 'keyword', group: 'false'

      # Without a query, collections come first, in title order
      within('.document.document-position-1') do
        expect(page).to have_css('h3 a', text: 'Alpha Omega Alpha Archives, 1894-1992')
        expect(page).to have_css('.blacklight-icons svg')
        expect(page).to have_css('.al-document-creator', text: 'Alpha Omega Alpha')
        expect(page).to have_css('.documentHeader .al-document-extent', text: /^15\.0 linear feet/)
        expect(page).to have_css(
          '.al-document-abstract-or-scope',
          text: /^Alpha Omega Alpha Honor Medical Society was founded in 1902/
        )
      end
    end

    it 'toggles a truncated abstract', :js do
      visit search_catalog_path q: '', search_field: 'keyword', group: 'false'

      within('.document[data-document-id="ehllhemingwayernest-sample"] .al-document-abstract-or-scope') do
        click_on 'view more'
        expect(page).to have_css 'button[aria-expanded="true"]', text: 'view less'
      end
    end

    it 'renders the online content label when there is online content' do
      visit search_catalog_path f: { collections: ['only'] }, search_field: 'keyword'

      # "Alpha Omega Alpha Archives, 1894-1992"
      within '.document[data-document-id="aoa271"]' do
        expect(page).to have_css('.al-online-content-icon')
      end

      # "The Italian or the confessional of the black penitents : typescript, 1930"
      within '.document[data-document-id="m0198-xml"]' do
        expect(page).to have_no_css('.al-online-content-icon')
      end
    end

    it 'does not include result numbers in the document header' do
      visit search_catalog_path q: '', search_field: 'keyword'

      expect(page).to have_css('.index_title')
      expect(page).to have_no_css('.document-counter')
    end

    it 'renders the bookmark option for all documents' do
      visit search_catalog_path q: '', search_field: 'keyword', group: 'false'

      expect(page).to have_css('article form.bookmark-toggle', count: 10)
    end

    it 'does not double escape entities in the heading' do
      visit search_catalog_path q: 'brief account', search_field: 'keyword'
      expect(page).to have_css(
        'h3.index_title',
        text: '"A brief account of the origin of the Alpha Omega Alpha Honorary Fraternity" - William W. Root, ca. 1967, n.d.'
      )
      expect(page).to have_no_css(
        'h3.index_title',
        text: /&quote;A brief account of the origin/
      )
    end

    # Very little metadata exists at the component level to drive any tests
    it 'renders metadata to meet minumum DACS requirements for a component'

    it 'renders facets', :js do
      visit search_catalog_path q: '', search_field: 'keyword'

      within('#facets') do
        within('.blacklight-collection') do
          expect(page).to have_css('h3 button', text: 'Collection')
          expect(page).to have_css('li .facet-label', text: 'Alpha Omega Alpha Archives, 1894-1992', visible: :hidden)
        end

        within('.blacklight-level') do
          expect(page).to have_css('h3 button', text: 'Level')
          expect(page).to have_css('li .facet-label', text: 'Series', visible: :hidden) # level != "otherlevel"
          expect(page).to have_css('li .facet-label', text: 'Binder', visible: :hidden) # "otherlevel" with alt value
          expect(page).to have_css('li .facet-label', text: 'Other', visible: :hidden) # "otherlevel" but missing alt val
        end

        within('.blacklight-creators') do
          expect(page).to have_css('h3 button', text: 'Creator')
          expect(page).to have_css('li .facet-label', text: 'Alpha Omega Alpha', visible: :hidden)
          expect(page).to have_css('li .facet-label', text: 'Stanford University', visible: :hidden)
        end

        within('.blacklight-names') do
          expect(page).to have_css('h3 button', text: 'Names')
          expect(page).to have_css('li .facet-label', text: 'Department of Special Collections and University Archives', visible: :hidden)
          expect(page).to have_css('li .facet-label', text: '1118 Badger Vine Special Collections', visible: :hidden)
        end

        within('.blacklight-repository') do
          expect(page).to have_css('h3 button', text: 'Repository')
          expect(page).to have_css('li .facet-label', text: 'National Library of Medicine. History of Medicine Division', visible: :hidden)
        end

        within('.blacklight-places') do
          expect(page).to have_css('h3 button', text: 'Places')
          expect(page).to have_css('li .facet-label', text: 'Mindanao Island (Philippines)', visible: :hidden)
          expect(page).to have_css('li .facet-label', text: 'Yosemite National Park (Calif.)', visible: :hidden)
        end

        within('.blacklight-access_subjects') do
          expect(page).to have_css('h3 button', text: 'Subjects')
          expect(page).to have_css('li .facet-label', text: 'Slides.', visible: :hidden)
          expect(page).to have_css('li .facet-label', text: 'Fraternizing', visible: :hidden)
        end

        within('.blacklight-access') do
          expect(page).to have_css('h3 button', text: 'Access')
          expect(page).to have_css('li .facet-label', text: 'Online access', visible: :hidden)
        end
      end
    end

    it 'renders the repository card when faceted on repository' do
      visit search_catalog_path f: {
        repository: ['National Library of Medicine. History of Medicine Division']
      }, search_field: 'keyword'

      expect(page).to have_css('.al-repository-card')
      expect(page).to have_css('.al-repository')
      expect(page).to have_no_css('.al-repository-extra')
    end

    it 'does not include repository card if not faceted on repository' do
      visit search_catalog_path q: '', search_field: 'keyword'

      expect(page).to have_css('.index_title')
      expect(page).to have_no_css('.al-repository-card')
    end

    it 'does not include repository card if faceted on something that is not repository' do
      visit search_catalog_path f: {
        names: ['Owner of the reel of yellow nylon rope']
      }, search_field: 'keyword'

      expect(page).to have_css('.index_title')
      expect(page).to have_no_css('.al-repository-card')
    end
  end

  describe 'breadcrumbs' do
    it 'links each ancestor of a component' do
      visit search_catalog_path q: 'expansion', search_field: 'keyword', group: 'false'
      # "Phase II: Expansion"
      within '.document[data-document-id="aoa271_aspace_791e5985d38f40cef215124fd2e240ad"] .breadcrumb-links' do
        expect(page).to have_link 'National Library of Medicine. History of Medicine Division'
        expect(page).to have_link 'Alpha Omega Alpha Archives'
        expect(page).to have_link 'Series I: Administrative Records'
        expect(page).to have_link 'Reports'
        expect(page).to have_link 'Expansion Plan'
        click_on 'Expansion Plan'
      end
      expect(page).to have_css 'h1', text: 'Expansion Plan'
    end

    # https://github.com/projectblacklight/arclight/issues/1533
    context 'with a component whose level is "collection"' do
      it "links its finding aid's top-level document" do
        visit search_catalog_path q: 'Inner Collection Level Component', search_field: 'keyword', group: 'false'
        within '.document[data-document-id="nested-collection-level_aspace_ncl_inner"] .breadcrumb-links' do
          expect(page).to have_link 'Nested Collection Level Test Papers, 1950-1960',
                                    href: solr_document_path('nested-collection-level')
        end
      end
    end
  end

  describe 'sorting' do
    it 'provides a dropdown with all the options' do
      visit search_catalog_path q: '', search_field: 'keyword'
      within '.sort-dropdown' do
        expect(page).to have_css '.dropdown-item', count: 7
      end
    end

    context 'when sorting by date' do
      # These records have no @normal; they tie, so they sort by title.
      let(:undated) do
        [
          'Ernest Hemingway Collection, 1901, 2014, and undated',
          'Inner Collection Level Component, 1950-1955',
          'REPO TEST National Commission on Acquired Immune Deficiency Syndrome Records 1983-1994'
        ]
      end
      # Both begin in 1950, so they sort by title.
      let(:same_year) { ['Nested Collection Level Test Papers, 1950-1960', 'Unprocessed correspondence collection, 1950-1960'] }

      it 'sorts oldest first by earliest year, then by title, with records lacking @normal last' do
        visit search_catalog_path(f: { level: ['Collection'] }, sort: 'date_asc', per_page: 20)

        titles = all('#documents article .document-title-heading a').map(&:text)
        expect(titles.first(2)).to eq ['Large collection sample, 1843-1872', 'Alpha Omega Alpha Archives, 1894-1992']
        expect(titles[5..6]).to eq same_year
        expect(titles.last(3)).to eq undated
      end

      it 'sorts newest first by earliest year, then by title, with records lacking @normal last' do
        visit search_catalog_path(f: { level: ['Collection'] }, sort: 'date_desc', per_page: 20)

        titles = all('#documents article .document-title-heading a').map(&:text)
        expect(titles.first(3)).to eq ['Robby Beyers photographs of the Leland Stanford Junior University Marching Band, 1970-2014', *same_year]
        expect(titles.last(3)).to eq undated
      end
    end

    context 'when sorting by relevance without a query' do
      let(:collection) { 'Alpha Omega Alpha Archives, 1894-1992' }

      it 'lists a collection and its components in the order they appear in the finding aid' do
        visit search_catalog_path(f: { collection: [collection] })

        titles = all('#documents article .document-title-heading a').map(&:text)
        expect(titles.first(4)).to eq [
          'Alpha Omega Alpha Archives, 1894-1992',
          'Series I: Administrative Records, 1902-1976, bulk 1975-1976',
          '"A brief account of the origin of the Alpha Omega Alpha Honorary Fraternity" - William W. Root, ca. 1967, n.d.',
          'Statements of purpose, c.1902'
        ]
      end

      it 'lists each collection\'s components in finding aid order when grouped' do
        visit search_catalog_path(f: { collection: [collection] }, group: 'true')

        titles = all('.grouped-documents article .document-title-heading a').map(&:text)
        expect(titles).to eq [
          'Series I: Administrative Records, 1902-1976, bulk 1975-1976',
          '"A brief account of the origin of the Alpha Omega Alpha Honorary Fraternity" - William W. Root, ca. 1967, n.d.',
          'Statements of purpose, c.1902'
        ]
      end
    end
  end

  describe 'highlighting' do
    context 'with a keyword query' do
      it 'highlights the snippets' do
        visit search_catalog_path q: 'student life', search_field: 'keyword'
        within '.document-position-1 .al-document-highlight' do
          expect(page).to have_css 'em', text: 'student life', count: 1
          expect(page).to have_css 'em', text: /^student$/, count: 1
          expect(page).to have_css 'em', text: 'students', count: 1
        end
      end
    end

    context 'with an empty query' do
      it 'does not highlight the snippets' do
        visit search_catalog_path q: '', search_field: 'keyword', group: 'false'
        within '.document-position-1' do
          expect(page).to have_no_css '.al-document-highlight'
        end
      end
    end

    context 'with a name query' do
      it 'highlights the snippets' do
        visit search_catalog_path q: 'william root', search_field: 'name'
        within '.document-position-1 .al-document-highlight' do
          expect(page).to have_css 'em', text: 'William', count: 1
          expect(page).to have_css 'em', text: 'Root', count: 2
        end
      end
    end
  end
end
