# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::SolrDocument do
  let(:document) { SolrDocument.new(id: '123') }

  describe '#parents' do
    context 'with multiple ancestors' do
      let(:document) do
        SolrDocument.new(
          id: 'abc123_item', ead_ssi: 'abc123',
          parent_ids_ssim: %w[abc123 abc123_series abc123_subseries],
          parent_unittitles_ssm: ['Finding aid', 'Series', 'Subseries'],
          parent_levels_ssm: %w[collection series subseries]
        )
      end

      it 'returns all ancestors from the top-level document to the immediate parent, excluding self' do
        expect(document.parents.map(&:id)).to eq %w[abc123 abc123_series abc123_subseries]
      end
    end

    context 'with a direct child of the top-level document' do
      let(:document) do
        SolrDocument.new(
          id: 'abc123_series', ead_ssi: 'abc123', parent_ids_ssim: ['abc123'],
          parent_unittitles_ssm: ['Finding aid'], parent_levels_ssm: ['collection']
        )
      end

      it 'returns only the top-level document' do
        expect(document.parents.map(&:id)).to eq ['abc123']
      end
    end

    context 'with a top-level document' do
      let(:document) { SolrDocument.new(id: 'abc123', ead_ssi: 'abc123', _root_: 'abc123') }

      it 'returns no ancestors' do
        expect(document.parents).to eq []
      end
    end
  end

  describe '#ancestors' do
    let(:document) do
      SolrDocument.new(
        id: 'abc123_series', ead_ssi: 'abc123', parent_ids_ssim: ['abc123'],
        parent_unittitles_ssm: ['Finding aid'], parent_levels_ssm: ['collection']
      )
    end

    it 'returns the same cached array as parents' do
      expect(document.ancestors).to be document.parents
    end
  end

  describe '#parent_ids' do
    let(:document) { SolrDocument.new(parent_ids_ssim: %w[abc123 abc123_c01]) }

    it 'reads the parent ids from the index' do
      expect(document.parent_ids).to eq %w[abc123 abc123_c01]
    end
  end

  describe '#parent_labels' do
    let(:document) { SolrDocument.new(parent_unittitles_ssm: ['My Collection', 'Series I']) }

    it 'reads the parent titles from the index' do
      expect(document.parent_labels).to eq ['My Collection', 'Series I']
    end
  end

  describe '#eadid' do
    let(:document) { SolrDocument.new(ead_ssi: ' abc123 ') }

    it 'reads the EAD ID from the index, stripping whitespace' do
      expect(document.eadid).to eq 'abc123'
    end

    context 'when the document does not have its own EAD ID' do
      let(:document) { SolrDocument.new(id: 'abc123_c01', collection: { docs: [{ id: 'abc123', ead_ssi: 'abc123' }] }) }

      it "falls back to the collection's EAD ID" do
        expect(document.eadid).to eq 'abc123'
      end
    end
  end

  describe '#root' do
    let(:document) { SolrDocument.new(_root_: 'abc123') }

    it 'reads the root document id from the index' do
      expect(document.root).to eq 'abc123'
    end
  end

  describe '#nest_path' do
    let(:document) { SolrDocument.new(_nest_path_: '/components#0') }

    it 'reads the nest path from the index' do
      expect(document.nest_path).to eq '/components#0'
    end
  end

  describe '#repository_config' do
    let(:document) { SolrDocument.new(repository_ssm: 'My Repository') }

    it 'is an instance of Arclight::Repository' do
      expect(document.repository_config).to be_a Arclight::Repository
    end

    it 'finds the correct repository' do
      expect(document.repository_config.name).to eq document.repository
    end
  end

  describe '#repository_and_unitid' do
    let(:document) do
      SolrDocument.new(repository_ssm: 'Repository Name', unitid_ssm: 'MS 123')
    end

    before { allow(Arclight.deprecation).to receive(:deprecation_warning) }

    it 'is deprecated' do
      document.repository_and_unitid
      expect(Arclight.deprecation).to have_received(:deprecation_warning).with(:repository_and_unitid, anything)
    end

    it 'joins the repository and unitid with a colon' do
      expect(document.repository_and_unitid).to eq 'Repository Name: MS 123'
    end

    context 'when the document does not have a unitid' do
      let(:document) { SolrDocument.new(repository_ssm: 'Repository Name') }

      it 'just returns the "Repository Name"' do
        expect(document.repository_and_unitid).to eq 'Repository Name'
      end
    end
  end

  describe '#digital_objects' do
    context 'when the document has a digital object' do
      let(:document) do
        SolrDocument.new(
          digital_objects_ssm: [
            { href: 'http://example.com', label: 'Label 1' }.to_json,
            { href: 'http://another-example.com', label: 'Label 2' }.to_json
          ]
        )
      end

      it 'is array of DigitalObjects' do
        expect(document.digital_objects.length).to eq 2
        expect(document.digital_objects).to all(be_a(Arclight::DigitalObject))
      end
    end

    context 'when the document does not have a digital object' do
      let(:document) { SolrDocument.new }

      it 'is a blank array' do
        expect(document.digital_objects).to be_blank
      end
    end
  end

  describe '#creators_with_roles' do
    context 'when the document has creators with roles' do
      let(:document) do
        SolrDocument.new(creators_with_roles_ssm: [{ name: 'Bingham, Sallie', role: 'col' }.to_json])
      end

      it 'deserializes the names with their roles' do
        expect(document.creators_with_roles).to eq [Arclight::NameWithRole.new(name: 'Bingham, Sallie', role: 'col')]
      end
    end

    context 'when the document was indexed without roles' do
      let(:document) { SolrDocument.new(creator_ssim: ['Bingham, Sallie']) }

      it 'falls back to the creator names' do
        expect(document.creators_with_roles).to eq [Arclight::NameWithRole.new(name: 'Bingham, Sallie')]
      end
    end
  end

  describe '#names_coll_with_roles' do
    context 'when the document has names with roles' do
      let(:document) do
        SolrDocument.new(names_coll_with_roles_ssm: [{ name: 'Alpha Omega Alpha', role: 'fmo' }.to_json])
      end

      it 'deserializes the names with their roles' do
        expect(document.names_coll_with_roles).to eq [Arclight::NameWithRole.new(name: 'Alpha Omega Alpha', role: 'fmo')]
      end
    end

    context 'when the document was indexed without roles' do
      let(:document) { SolrDocument.new(names_coll_ssim: ['Alpha Omega Alpha']) }

      it 'falls back to the collection names' do
        expect(document.names_coll_with_roles).to eq [Arclight::NameWithRole.new(name: 'Alpha Omega Alpha')]
      end
    end
  end

  describe '#names_with_roles' do
    context 'when the document has names with roles' do
      let(:document) do
        SolrDocument.new(names_with_roles_ssm: [{ name: 'Bentley, Joseph Clayton', role: 'egr' }.to_json])
      end

      it 'deserializes the names with their roles' do
        expect(document.names_with_roles).to eq [Arclight::NameWithRole.new(name: 'Bentley, Joseph Clayton', role: 'egr')]
      end
    end

    context 'when the document was indexed without roles' do
      let(:document) { SolrDocument.new(names_ssim: ['Bentley, Joseph Clayton']) }

      it 'falls back to the names' do
        expect(document.names_with_roles).to eq [Arclight::NameWithRole.new(name: 'Bentley, Joseph Clayton')]
      end
    end
  end

  describe '#normalized_title' do
    let(:document) { SolrDocument.new(normalized_title_ssm: 'My Title, 1990-2000') }

    it 'uses the normalized title from index-time' do
      expect(document.normalized_title).to eq 'My Title, 1990-2000'
    end
  end

  describe '#normalized_date' do
    let(:document) { SolrDocument.new(normalized_date_ssm: '1990-2000') }

    it 'uses the normalized date from index-time' do
      expect(document.normalized_date).to eq '1990-2000'
    end
  end

  describe '#containers' do
    let(:document) { SolrDocument.new(containers_ssim: ['box 1', 'folder 4-5', 'box ABC']) }

    it 'handles capitalization properly' do
      expect(document.containers.first).to eq 'Box 1'
      expect(document.containers.last).to eq 'Box ABC'
    end

    it 'uses our rules for joining' do
      expect(document.containers.join(', ')).to eq 'Box 1, Folder 4-5, Box ABC'
    end
  end

  describe '#terms' do
    let(:document) { SolrDocument.new(userestrict_html_tesm: 'Must use gloves with photos.') }

    it 'uses the self terms' do
      expect(document.terms).to eq 'Must use gloves with photos.'
    end
  end

  describe '#parent_restrictions' do
    let(:document) { SolrDocument.new(parent_access_restrict_tesm: 'No access.') }

    it 'uses the parent_restrictions' do
      expect(document.parent_restrictions).to eq 'No access.'
    end
  end

  describe '#parent_terms' do
    let(:document) { SolrDocument.new(parent_access_terms_tesm: 'Must use gloves with photos.') }

    it 'uses the parent_terms' do
      expect(document.parent_terms).to eq 'Must use gloves with photos.'
    end
  end

  describe '#collection' do
    let(:document) { SolrDocument.new(id: 'blah', collection: { docs: [{ id: 'abc123' }] }) }

    it 'creates a SolrDocument of the first parent document' do
      expect(document.collection).to be_an SolrDocument
      expect(document.collection.id).to eq 'abc123'
    end

    context 'when the document is a component with a level of "collection"' do
      let(:document) do
        SolrDocument.new(id: 'abc123_def', level_ssm: ['Collection'], component_level_isim: [1],
                         collection: { docs: [{ id: 'abc123' }] })
      end

      it "returns its finding aid's top-level document, not the component itself" do
        expect(document.collection.id).to eq 'abc123'
      end
    end
  end

  describe '#collection?' do
    it 'is true for the top-level document of a finding aid' do
      expect(SolrDocument.new(level_ssm: ['collection'], component_level_isim: [0])).to be_collection
    end

    it 'is true for a top-level document whose level is not "collection"' do
      expect(SolrDocument.new(level_ssm: ['Record Group'], component_level_isim: [0])).to be_collection
    end

    it 'is false for a component with a level of "collection"' do
      expect(SolrDocument.new(level_ssm: ['Collection'], component_level_isim: [1])).not_to be_collection
    end
  end

  describe '#highlights' do
    before { allow(document).to receive(:response).and_return(response) }

    context 'without any highlighting data at all' do
      let(:response) { { 'highlighting' => {} } }

      it 'handles gracefully' do
        expect(document.highlights).to be_falsey
      end
    end

    context 'without any highlighting hits for document' do
      let(:response) { { 'highlighting' => { document.id => {} } } }

      it 'handles gracefully' do
        expect(document.highlights).to be_falsey
      end
    end

    context 'with highlighting hits for document but wrong field' do
      let(:response) { { 'highlighting' => { document.id => { 'title' => %w[my hits] } } } }

      it 'handles gracefully' do
        expect(document.highlights).to be_falsey
      end
    end

    context 'with highlighting hits' do
      let(:response) { { 'highlighting' => { document.id => { 'text' => %w[my hits] } } } }

      it 'handles gracefully' do
        expect(document.highlights).to be_truthy
        expect(document.highlights.length).to eq 2
        expect(document.highlights.join).to eq 'myhits'
      end
    end
  end
end
