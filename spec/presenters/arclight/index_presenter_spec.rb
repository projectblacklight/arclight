# frozen_string_literal: true

require 'spec_helper'

describe Arclight::IndexPresenter, type: :presenter do
  subject { presenter }

  let(:view_context) { ActionView::Base.new(ActionView::LookupContext.new([]), {}, nil) }

  let(:config) { Blacklight::Configuration.new }

  let(:presenter) { described_class.new(document, view_context, config) }

  let(:document) do
    SolrDocument.new(id: 1,
                     'normalized_title_ssm' => 'My Title, 1900-2000')
  end

  before do
    config.index.title_field = :normalized_title_ssm
    config.index.html_title_field = :normalized_title_ssm
    allow(view_context).to receive_messages(document_index_view_type: :list, action_name: :index)
  end

  describe '#heading' do
    it 'uses normalized title' do
      expect(presenter.heading).to eq 'My Title, 1900-2000'
    end

    context 'with a formatted title' do
      let(:document) do
        SolrDocument.new(super().to_h.merge('normalized_title_html_ssm' => ['<unittitle>My <emph render="italic">Title</emph></unittitle>, 1900-2000']))
      end

      it 'formats the heading in HTML views' do
        view_context.formats = [:html]
        expect(presenter.heading).to eq 'My <em>Title</em>, 1900-2000'
      end

      it 'uses plain text for JSON, feeds, and text views' do
        %i[json atom rss text].each do |format|
          view_context.formats = [format]
          expect(presenter.heading).to eq 'My Title, 1900-2000'
        end
      end
    end
  end

  describe '#label' do
    it 'uses normalized title' do
      expect(presenter.label).to eq 'My Title, 1900-2000'
    end
  end
end
