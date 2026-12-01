# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::SolrDocument do
  let(:document) { SolrDocument.new(id: '123') }

  describe 'custom accessors' do
    it { expect(document).to respond_to(:parent_ids) }
    it { expect(document).to respond_to(:parent_labels) }
    it { expect(document).to respond_to(:eadid) }
    it { expect(document).to respond_to(:root) }
    it { expect(document).to respond_to(:nest_path) }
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

  describe 'digital objects' do
    let(:document) do
      SolrDocument.new(
        digital_objects_ssm: [
          { href: 'http://example.com', label: 'Label 1' }.to_json,
          { href: 'http://another-example.com', label: 'Label 2' }.to_json
        ]
      )
    end

    describe '#digital_objects' do
      context 'when the document has a digital object' do
        it 'is array of DigitalObjects' do
          expect(document.digital_objects.length).to eq 2
          document.digital_objects.all? do |object|
            expect(object).to be_a Arclight::DigitalObject
          end
        end
      end

      context 'when the document does not have a digital object' do
        let(:document) { SolrDocument.new }

        it 'is a blank array' do
          expect(document.digital_objects).to be_blank
        end
      end
    end
  end

  describe '#normalized_title' do
    let(:document) { SolrDocument.new(normalized_title_ssm: 'My Title, 1990-2000') }

    it 'uses the normalized title from index-time' do
      expect(document.normalized_title).to eq 'My Title, 1990-2000'
    end
  end

  describe '#normalize_date' do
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

  describe 'formatted titles' do
    let(:document) do
      SolrDocument.new(
        normalized_title_ssm: ['Research & papers, 2000'],
        normalized_title_html_ssm: ['<unittitle>Research &amp; <title render="italic">papers</title></unittitle>, 2000'],
        parent_unittitles_ssm: ['Parent papers'],
        parent_unittitles_html_ssm: ['<unittitle>Parent <emph render="bold">papers</emph></unittitle>']
      )
    end

    it 'renders safe formatted HTML while retaining a plain title' do
      expect(document.normalized_title).to eq 'Research &amp; <em>papers</em>, 2000'
      expect(document.normalized_title).to be_html_safe
      expect(document.plain_normalized_title).to eq 'Research & papers, 2000'
    end

    it 'keeps collection facet values plain' do
      collection = SolrDocument.new(document.to_h.merge('level_ssm' => ['Collection']))
      expect(collection.collection_name).to eq 'Research & papers, 2000'
    end

    it 'formats parent labels' do
      expect(document.parent_labels).to eq ['Parent <strong>papers</strong>']
      expect(document.parent_labels.first).to be_html_safe
    end

    it 'strips unsafe HTML' do
      unsafe_document = SolrDocument.new(normalized_title_html_ssm: ['<emph render="italic" onclick="bad()">Title</emph><script>bad()</script>'])
      expect(unsafe_document.normalized_title).to include '<em>Title</em>'
      expect(unsafe_document.normalized_title).not_to include 'onclick', '<script>'
    end

    it 'escapes plain titles during a partial reindex' do
      plain_document = SolrDocument.new(document.to_h.except('normalized_title_html_ssm', 'parent_unittitles_html_ssm'))
      expect(plain_document.normalized_title).to eq 'Research &amp; papers, 2000'
      expect(plain_document.parent_labels).to eq ['Parent papers']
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
