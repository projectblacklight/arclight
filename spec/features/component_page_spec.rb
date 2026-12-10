# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Component Page' do
  let(:doc_id) { 'aoa271_aspace_843e8f9f22bac69872d0802d6fffbb04' }
  let(:download_config) do
    ActiveSupport::HashWithIndifferentAccess.new(
      default: {
        pdf: {
          href: 'http://example.com/sample.pdf',
          size: '1.23MB'
        },
        ead: {
          href: 'http://example.com/sample.xml',
          size: 123_456
        }
      }
    )
  end

  before do
    allow(Arclight::DocumentDownloads).to receive(:config).and_return(download_config)
    visit solr_document_path(id: doc_id)
  end

  describe 'label/title' do
    it 'does not double escape entities in the heading' do
      expect(page).to have_css('h1', text: /"A brief account of the origin of/)
      expect(page).to have_no_css('h1', text: /^&quot;A brief account of the origin of/)
    end

    context 'when the eadid has a period' do
      let(:doc_id) { 'm0198-xml_aspace_ref11_d0s' }

      it 'is visitable with the period replaced by a hyphen' do
        expect(page).to have_css 'h1', text: 'Pages 1-78'
      end
    end
  end

  describe 'creators' do
    it 'shows the creators with their roles' do
      within 'dd.blacklight-creators' do
        expect(page).to have_link 'Anfinsen, Christian B.'
        expect(page).to have_css('.text-muted', text: 'correspondent')
      end
    end
  end

  describe 'Indexed Terms names section' do
    it 'includes names dt subheading text' do
      expect(page).to have_css('dt.blacklight-names', text: 'Names:')
    end

    it 'includes names dd link text' do
      expect(page).to have_css('dd a', text: "Robertson's Crab House")
    end
  end

  describe 'Indexed Terms places section' do
    it 'includes places dt subheading text' do
      expect(page).to have_css('dt.blacklight-places', text: 'Places:')
    end

    it 'includes places dd link text' do
      expect(page).to have_css('dd a', text: 'Popes Creek (Md.)')
    end
  end

  describe 'Indexed Terms subjects section' do
    let(:doc_id) { 'aoa271_aspace_01daa89087641f7fc9dbd7a10d3f2da9' }

    it 'includes subjects dt subheading text' do
      expect(page).to have_css('dt.blacklight-access_subjects', text: 'Subjects:')
    end

    it 'includes subjects dd link text' do
      expect(page).to have_css('dd.blacklight-access_subjects a', text: 'Records')
    end
  end

  describe 'direct online content items' do
    it 'includes links to online content' do
      expect(page).to have_css('.al-digital-object', text: 'Folder of digitized stuff')
    end
  end

  describe 'metadata' do
    let(:doc_id) { 'aoa271_aspace_dc2aaf83625280ae2e193beb3f4aea78' }

    it 'uses our rules for displaying containers' do
      expect(page).to have_css('dd', text: 'Box 1, Folder 4-5')
    end

    it 'shows misc notes' do
      expect(page).to have_css('dt', text: 'Appraisal information')
      expect(page).to have_css('dd', text: /^Materials for this group were selected/)
      expect(page).to have_css('dt', text: 'Custodial history')
      expect(page).to have_css('dd', text: /^These papers were maintained by the staff/)
    end

    it 'shows configured component fields' do
      expect(page).to have_css('dt', text: 'Extent')
      expect(page).to have_css('dd', text: /^2 Linear Feet/)
      expect(page).to have_css('dt', text: 'Language')
      expect(page).to have_css('dd', text: 'English')
      expect(page).to have_css('dt', text: 'Physical description')
      expect(page).to have_css('dd', text: /^Mixed Materials/)
      expect(page).to have_css('dt', text: 'Dimensions')
      expect(page).to have_css('dd', text: /^various/)
      expect(page).to have_css('dt', text: 'Physical facet')
      expect(page).to have_css('dd', text: /^Boxes and folders/)
      expect(page).to have_css('dt', text: 'Scope and content')
      expect(page).to have_css('table thead tr th', text: 'GHI')
      expect(page).to have_css('dt', text: 'Bibliography')
      expect(page).to have_css('dd', text: /^Honor Societies in America\. New York : Baird, 1920\./)
    end
  end

  describe 'other materials fields' do
    let(:doc_id) { 'aoa271_aspace_0d7174f0081ee8fd43f08872cfd7adc3' }

    it 'displays relatedmaterial' do
      expect(page).to have_css('dt', text: 'Related material')
      expect(page).to have_css('dd', text: /^Records relating to the Alpha Omega Commission are held/)
    end

    it 'displays separatedmaterial' do
      expect(page).to have_css('dt', text: 'Separated material')
      expect(page).to have_css('dd', text: /^Photographs and sound recordings have been transferred/)
    end

    it 'displays originalsloc' do
      expect(page).to have_css('dt', text: 'Location of originals')
      expect(page).to have_css('dd', text: /^File contains photocopies of original still held by the donor/)
    end
  end

  describe 'odd' do
    let(:doc_id) { 'umich-bhl-851981_aspace_533f0fb03170d86408e0b1dde0d92fa7' }

    it 'displays odd' do
      expect(page).to have_css('dt', text: 'Other descriptive data')
      expect(page).to have_css('dd', text: /^WJR and WMAQ/)
    end
  end

  describe 'collection context', :js do
    # The hierarchy loads in nested turbo-frames, and each frame that loads pushes the
    # nodes below it further down the page. Wait for it to finish loading so a click
    # doesn't land on whatever has moved into the spot where the target used to be.
    def wait_for_hierarchy_to_load
      within '#collection-context' do
        expect(page).to have_css '.al-hierarchy-highlight'
        expect(page).to have_no_css 'turbo-frame[busy]'
      end
    end

    before { wait_for_hierarchy_to_load }

    it 'has ancestor component with badge having children count' do
      within '#collection-context' do
        expect(page).to have_css(
          'li a',
          text: 'Series I: Administrative Records, 1902-1976'
        )
        expect(page).to have_css('.al-number-of-children-badge', text: '25')
        expect(page).to have_css('.al-online-content-icon')
      end
    end

    describe 'siblings and highlighted self' do
      it 'has all siblings' do
        within '#collection-context' do
          expect(page).to have_css(
            'li.al-hierarchy-highlight:nth-child(1)',
            text: /"A brief account of the origin/
          )
          expect(page).to have_css 'li:nth-child(2)', text: 'Statements of purpose, c.1902'
          expect(page).to have_css 'li:nth-child(3)',
                                   text: 'Constitution - notes on drafting of constitution, c.1902-1903'
        end
      end
    end

    it 'supports clicks within collection context' do
      within '#collection-context' do
        click_on('Statements of purpose, c.1902')
      end
      expect(page).to have_css 'h1', text: 'Statements of purpose, c.1902'
      within '#collection-context' do
        expect(page).to have_css 'li.al-hierarchy-highlight', text: 'Statements of purpose, c.1902'
        expect(page).to have_css '.document-title-heading', text: /"A brief account of the origin/
        expect(page).to have_css(
          '.document-title-heading',
          text: 'Constitution - notes on drafting of constitution, c.1902-1903'
        )
        click_on 'Constitution - notes on drafting of constitution, c.1902-1903'
      end
      expect(page).to have_css 'h1', text: 'Constitution - notes on drafting of constitution, c.1902-1903'
      within '#collection-context' do
        expect(page).to have_css(
          'li.al-hierarchy-highlight',
          text: 'Constitution - notes on drafting of constitution, c.1902-1903'
        )
        first('.btn-secondary', text: 'Expand').click
        expect(page).to have_css '.document-title-heading', text: 'Statements of purpose, c.1902'
        expect(page).to have_css '.document-title-heading', text: 'Constitution and by-laws - drafts, 1902-1904'
      end
    end

    context 'with duplicate titles' do
      let(:doc_id) { 'lc0100_aspace_c5ef89d4ae68bb77e7c641f3edb3f1c8' }

      it 'does not highlight duplicate titles' do
        within '#collection-context .al-hierarchy-highlight' do
          expect(page).to have_css '.document-title-heading', text: 'Item AA201', count: 1
        end
      end
    end

    context 'when there are more than ten previous sibling documents for the current document' do
      let(:doc_id) { 'lc0100_aspace_ca60f0c03c4638b89e0348c3c6f7b50e' }

      it 'hides all but the first sibling document items' do
        within '#collection-context' do
          expect(page).to have_css '.document-title-heading', text: 'Item AA001'
          expect(page).to have_css '.document-title-heading', text: 'Item AA002'
          expect(page).to have_css '.document-title-heading', text: 'Item AA003'
          expect(page).to have_no_css '.document-title-heading', text: 'Item AA004'
          expect(page).to have_css '.document-title-heading', text: 'Item AA059'
        end
      end

      it 'offers a button for displaying the hidden sibling document items' do
        within '#collection-context' do
          expect(page).to have_css '.btn-secondary', text: 'Expand'
          expect(page).to have_no_css '.document-title-heading', text: 'Item AA004'

          first('.btn-secondary', text: 'Expand').click

          expect(page).to have_css '.document-title-heading', text: 'Item AA004'
        end
      end
    end

    context 'when on a deeply nested component' do
      let(:doc_id) { 'aoa271_aspace_6ea193f778e553ca9ea0d00a3e5a1891' }

      # The document's branch is the 22nd (index 21) of its series' 25 children, so the
      # window of 10 siblings starts 5 before it.
      # Lazy frames only load once scrolled into view, so the frames along the document's
      # branch must load eagerly for the branch to be expanded down to the document.
      it 'eagerly loads the children of each of the document\'s ancestors' do
        within '#collection-context' do
          %w[
            al-hierarchy-aoa271_aspace_563a320bb37d24a9e1e6f7bf95b52671-window
            al-hierarchy-aoa271_aspace_238a0567431f36f49acea49ef576d408-sidebar
            al-hierarchy-aoa271_aspace_f934f1add34289f28bd0feb478e68275-sidebar
          ].each do |frame_id|
            expect(page).to have_css "turbo-frame##{frame_id}:not([loading='lazy'])"
          end
        end
      end

      it 'centers the window of siblings on the branch containing the document' do
        within '#collection-context' do
          expect(page).to have_css(
            'turbo-frame#al-hierarchy-aoa271_aspace_563a320bb37d24a9e1e6f7bf95b52671-window[src*="offset=16"]'
          )
        end
      end

      it 'enables expanding nodes outside of own ancestor tree' do
        within '#collection-context' do
          find('#aoa271_aspace_01daa89087641f7fc9dbd7a10d3f2da9-hierarchy-item .al-toggle-view-children').click
          expect(page).to have_css '.document-title-heading', text: 'Miscellaneous 1999'
        end
      end

      it 'includes ancestor\'s preceding sibling when clicking ancestor\'s Expand button' do
        within '#collection-context' do
          within('#collapsible-hierarchy-aoa271_aspace_563a320bb37d24a9e1e6f7bf95b52671') do
            first('.btn-secondary', text: 'Expand').click
          end
          expect(page).to have_css '.document-title-heading', text: 'Officers and directors - lists, 1961, n.d.'
        end
      end
    end

    context 'when on a component with an eadid with . normalized to -' do
      let(:doc_id) { 'pc0170-xml_aspace_ref1_z0j' }

      it 'expands child nodes when clicked' do
        within '#collection-context' do
          find('#pc0170-xml_aspace_ref5_edi-hierarchy-item .al-toggle-view-children').click
          expect(page).to have_css '.document-title-heading', text: 'Restricted images, 1979-2000'
        end
      end
    end
  end

  describe 'access section' do
    it 'has access metadata' do
      expect(page).to have_css 'dt', text: 'Location of this collection:'
      expect(page).to have_css 'dd', text: 'Building 38, Room 1E-21'

      expect(page).to have_css 'dt', text: 'Parent restrictions:'
      expect(page).to have_css 'dd', text: /^RESTRICTED: Access to these folders requires prior written approval./
      expect(page).to have_css 'dt', text: 'Parent terms of access:'
      expect(page).to have_css 'dd', text: /^Copyright was transferred to the public domain./

      expect(page).to have_css 'dt', text: 'Contact:'
      expect(page).to have_css 'dd', text: 'hmdref@nlm.nih.gov'
    end
  end

  describe 'bookmark' do
    it 'renders the bookmark option' do
      within '.title-container' do
        expect(page).to have_css('form.bookmark-toggle')
      end
    end
  end

  describe 'breadcrumb' do
    it 'links home, collection, and parents' do
      within '.al-show-breadcrumb' do
        expect(page).to have_link 'Home'
        expect(page).to have_link 'National Library of Medicine. History of Medicine Division'
        expect(page).to have_link 'Alpha Omega Alpha Archives, 1894-1992'
        expect(page).to have_link 'Series I: Administrative Records, 1902-1976, bulk 1975-1976'
        expect(page).to have_link count: 4
      end
    end

    context 'with a deeply nested component' do
      let(:doc_id) { 'aoa271_aspace_e8755922a9336970292ca817983e7139' }

      it 'links home, collection, and every parent' do
        within '.al-show-breadcrumb' do
          expect(page).to have_link 'Home'
          expect(page).to have_link 'National Library of Medicine. History of Medicine Division'
          expect(page).to have_link 'Alpha Omega Alpha Archives, 1894-1992'
          expect(page).to have_link 'Series I: Administrative Records, 1902-1976, bulk 1975-1976'
          expect(page).to have_link 'Reports'
          expect(page).to have_link 'New Building'
          expect(page).to have_link count: 6
        end
      end
    end

    # https://github.com/projectblacklight/arclight/issues/1533
    context 'with an ancestor whose level is "collection"' do
      let(:doc_id) { 'nested-collection-level_aspace_ncl_inner_file' }

      it "links the finding aid's top-level document and that ancestor separately" do
        within '.al-show-breadcrumb' do
          expect(page).to have_link 'Nested Collection Level Test Papers, 1950-1960',
                                    href: solr_document_path('nested-collection-level')
          expect(page).to have_link 'Inner Collection Level Component',
                                    href: solr_document_path('nested-collection-level_aspace_ncl_inner')
        end
      end
    end
  end

  # A component whose level of description is "collection" is still a component,
  # not its finding aid's top-level document. See https://github.com/projectblacklight/arclight/issues/1533
  context 'with a level of "collection"' do
    let(:doc_id) { 'nested-collection-level_aspace_ncl_inner' }

    it 'renders as a component within its finding aid' do
      expect(page).to have_css 'h1', text: 'Inner Collection Level Component'
      expect(page).to have_css '#contents h2', text: 'Contents'
      expect(page).to have_no_css '#metadata'

      within '.al-show-breadcrumb' do
        expect(page).to have_link 'Nested Collection Level Test Papers, 1950-1960',
                                  href: solr_document_path('nested-collection-level')
      end
    end
  end

  context 'with content that has file downloads', :js do
    let(:doc_id) { 'a0011-xml_aspace_ref6_lx4' }

    it 'renders links to the files for download' do
      within '.al-show-actions-box-downloads-container' do
        click_on 'Download'
        expect(page).to have_link 'Finding aid'
        expect(page).to have_link 'EAD'
      end
    end
  end
end
