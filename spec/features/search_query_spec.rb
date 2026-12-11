# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Search queries' do
  describe 'multi-term queries' do
    context 'when a query has 4 terms, all present in a component' do
      it 'returns the component' do
        visit search_catalog_path q: 'articles incorporation revised constitution', search_field: 'keyword'
        expect(page).to have_css '.index_title', text: /Amendments to articles of incorporation and revised constitution/
      end
    end

    context 'when a query has 4 terms, 1 is nonsense' do
      it 'requires all terms to match; no results' do
        visit search_catalog_path q: 'articles incorporation revised zzznonsensezzz', search_field: 'keyword'
        expect(page).to have_css 'h2', text: /No results found/
      end
    end

    context 'when a query has 5 terms, 1 is nonsense' do
      it 'can match on all but one; returns the component' do
        visit search_catalog_path q: 'articles incorporation revised constitution zzznonsensezzz', search_field: 'keyword'
        expect(page).to have_css '.index_title', text: /Amendments to articles of incorporation and revised constitution/
      end
    end
  end

  describe 'default keyword search for' do
    context 'with an EAD ID' do
      it 'returns a collection with a matching EAD ID' do
        visit search_catalog_path q: 'umich-bhl-851981', search_field: 'keyword'
        expect(page).to have_css '.index_title', text: /Interlochen Center for The Arts records/
      end
    end

    context 'with a component ref ID' do
      it 'returns a component with a matching ref' do
        visit search_catalog_path q: 'aspace_563a320bb37d24a9e1e6f7bf95b52671', search_field: 'keyword'
        expect(page).to have_css '.index_title', text: /Series I: Administrative Records/
      end
    end

    context 'with a component full ID (with eadid & ref)' do
      it 'returns a component with a matching full ID' do
        visit search_catalog_path q: 'aoa271_aspace_2d7e583e94eb2b46d5dd1a0ec4cdca1f', search_field: 'keyword'
        expect(page).to have_css '.index_title', text: /Dr. Root and L. Raymond Higgins/
      end
    end

    context 'with a container' do
      it 'returns a component with a matching container' do
        visit search_catalog_path q: '"box 92"', search_field: 'keyword'
        expect(page).to have_css '.index_title', text: /Card index/
      end
    end

    context 'with a language' do
      it 'returns a component with a matching language' do
        visit search_catalog_path q: 'english', search_field: 'keyword'
        expect(page).to have_css '.index_title', text: /Stanford University student life photograph album/
      end
    end

    context 'when terms appear in different ancestor component titles' do
      it 'returns a component where one term hit is only in its parent title' do
        visit search_catalog_path q: 'administrative hippocrates', search_field: 'keyword'
        expect(page).to have_css '.index_title', text: /The constitution of the Alpha Omega/
      end
    end

    context 'when the search contains stand-alone punctuation' do
      it 'returns results' do
        visit search_catalog_path q: 'constitution amendments - drafts', search_field: 'keyword'
        expect(page).to have_css '.index_title', text: /Constitution amendments - drafts/
      end
    end

    context 'when matching collection fields' do
      it 'matches the title' do
        visit search_catalog_path q: 'student life', search_field: 'keyword', f: { collections: ['only'] }
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Stanford University student life photograph album/
        end
      end

      it 'matches the biographical note' do
        visit search_catalog_path q: 'boorishness', search_field: 'keyword'
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Alpha Omega Alpha Archives/
        end
      end

      it 'matches the bioghist note' do
        visit search_catalog_path q: 'Hippocratic oath', search_field: 'keyword'
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Alpha Omega Alpha Archives/
        end
      end

      it 'matches an odd note without a <p> tag' do
        visit search_catalog_path q: 'Jim Labosier', search_field: 'keyword'
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Alpha Omega Alpha Archives/
        end
      end

      it 'matches a relatedmaterial note with nested structured tags within a <p> tag' do
        visit search_catalog_path q: 'HMD MS ACC 496', search_field: 'keyword'
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Alpha Omega Alpha Archives/
        end
      end
    end

    context 'when matching component fields' do
      it 'matches the title' do
        visit search_catalog_path q: 'a brief account', search_field: 'keyword', f: { level: ['File'] }
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /A brief account/
        end
      end

      it 'matches the userestrict note' do
        visit search_catalog_path q: 'Original photographs must be handled using gloves', search_field: 'keyword'
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Series VI: Photographs/
        end
      end

      it 'matches the unitid' do
        visit search_catalog_path q: 'MS C 271.VI', search_field: 'keyword'
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Series VI: Photographs/
        end
      end
    end

    context 'when the search is a quoted phrase' do
      it 'does a narrow search that has 1 hit' do
        visit search_catalog_path q: '"a brief account"', search_field: 'keyword'
        expect(page).to have_css '.index_title', count: 1
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /A brief account/
        end
      end
    end

    context 'when terms match multiple titles' do
      it 'matches titles with a boost for multiple hits' do
        visit search_catalog_path q: 'alpha omega alpha', search_field: 'keyword', group: 'false'
        expect(page).to have_css '.index_title', count: 10
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Alpha Omega Alpha Archives, 1894-1992/
        end
      end
    end
  end

  describe 'fielded search for' do
    context 'with the name field' do
      it 'ranks matching names' do
        visit search_catalog_path q: 'root', search_field: 'name'
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Dr. Root and L. Raymond Higgins/
        end
        within('.document-position-2') do
          expect(page).to have_css '.index_title', text: /Series I: Administrative Records/
        end
        within('.document-position-3') do
          expect(page).to have_css '.index_title', text: /Alpha Omega Alpha Archives/
        end
      end
    end

    context 'with the place field' do
      it 'matches places' do
        visit search_catalog_path q: 'island', search_field: 'place'
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Alpha Omega Alpha Archives/
        end
      end
    end

    context 'with the subject field' do
      it 'matches subjects' do
        visit search_catalog_path q: 'medicine', search_field: 'subject'
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Alpha Omega Alpha Archives/
        end
      end
    end

    context 'with the title field' do
      it 'ranks matching titles' do
        visit search_catalog_path q: 'motto', search_field: 'title'
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Plans for motto/
        end
        within('.document-position-2') do
          expect(page).to have_css '.index_title', text: /Dr. Root and L. Raymond Higgins/
        end
      end
    end

    context 'with the container field' do
      it 'matches containers' do
        visit search_catalog_path q: '"folder 12"', search_field: 'container'
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Amendments to articles of incorporation/
        end
      end

      it 'matches containers at the collection level' do
        visit search_catalog_path q: '"box 2"', search_field: 'container', f: { level: ['Collection'] }
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Unprocessed correspondence collection/
          expect(page).to have_css '.al-document-container', text: 'Box 1, Box 2'
        end
      end
    end

    context 'with the identifier field' do
      it 'matches identifiers' do
        visit search_catalog_path q: 'aoa271', search_field: 'identifier'
        within('.document-position-1') do
          expect(page).to have_css '.index_title', text: /Alpha Omega Alpha Archives/
        end
      end
    end
  end

  describe 'advanced search' do
    it 'searches the chosen field' do
      visit advanced_search_catalog_path
      within 'form.advanced' do
        fill_in 'Name', with: 'root'
        click_on 'Search'
      end

      within('.document-position-1') do
        expect(page).to have_css '.index_title', text: /Dr. Root and L. Raymond Higgins/
      end
      within('.document-position-2') do
        expect(page).to have_css '.index_title', text: /Series I: Administrative Records/
      end
      within('.document-position-3') do
        expect(page).to have_css '.index_title', text: /Alpha Omega Alpha Archives/
      end
    end

    it 'limits the values displayed for many-valued facets' do
      visit advanced_search_catalog_path

      within '#advanced_search_facets .blacklight-names' do
        # Blacklight reserves one of the 50 returned values for facet pagination.
        expect(page).to have_field type: 'checkbox', count: 49
      end
    end

    it 'finds results matching any selected value in a facet' do
      visit advanced_search_catalog_path
      within 'form.advanced' do
        within '#advanced_search_facets .blacklight-names' do
          check 'Root, William Webster, 1867-1932'
          check 'Beyers, Robby'
        end
        click_on 'Search'
      end

      expect(page).to have_css '.constraint-value .filter-value',
                               exact_text: 'Root, William Webster, 1867-1932 OR Beyers, Robby',
                               count: 1
      within '#documents' do
        expect(page).to have_css '.index_title', text: /Alpha Omega Alpha Archives/
        expect(page).to have_css '.index_title', text: /Robby Beyers photographs of the Leland Stanford Junior University Marching Band/
      end
    end
  end

  describe 'stemming is appropriate and not overly aggressive' do
    it 'does not stem "eugenics" to "eugen" in a search' do
      visit search_catalog_path q: 'eugenics', search_field: 'keyword'
      expect(page).to have_css 'input#q[value="eugenics"]'
      expect(page).to have_no_css '.index_title', text: /Interlochen Center for The Arts records/
    end

    it 'stems "walks" to "walk" in a search' do
      visit search_catalog_path q: 'walks', search_field: 'keyword'
      expect(page).to have_css '.index_title', text: /Series III: Correspondence, 1894-1992/
    end
  end

  context 'when two terms match two docs but proximity differs (pf test)' do
    it 'counts the doc where the terms are in close proximity as more relevant' do
      visit search_catalog_path q: 'splendiferous escapades', search_field: 'keyword'
      within('.document-position-1') do
        expect(page).to have_css '.al-document-abstract-or-scope',
                                 text: /This will test the splendiferous escapades phrase/
      end
    end

    it 'counts the doc where the terms are are far apart as less relevant' do
      visit search_catalog_path q: 'splendiferous escapades', search_field: 'keyword'
      within('.document-position-2') do
        expect(page).to have_css '.al-document-abstract-or-scope',
                                 text: /This splendiferous test will help/
      end
    end
  end
end
