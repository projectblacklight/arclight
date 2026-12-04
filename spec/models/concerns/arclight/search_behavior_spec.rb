# frozen_string_literal: true

require 'spec_helper'

describe Arclight::SearchBehavior do
  subject(:search_builder_instance) { search_builder.with(user_params) }

  let(:user_params) { {} }
  let(:solr_params) { {} }
  let(:context) { CatalogController.new }
  let(:search_builder_class) do
    Class.new(Blacklight::SearchBuilder).tap do |klass|
      include Blacklight::Solr::SearchBuilderBehavior
      klass.include(described_class)
    end
  end
  let(:search_builder) { search_builder_class.new(context) }

  describe '#add_hierarchy_behavior' do
    let(:solr_params) { {} }

    context 'when the action is hierarchy' do
      before do
        allow(context).to receive(:action_name).and_return('hierarchy')
      end

      context 'with a parent id containing a space' do
        let(:user_params) { { id: 'abc 123_def' } }

        it 'filters to the children of the parent with the term query parser' do
          search_builder_instance.add_hierarchy_behavior(solr_params)
          expect(solr_params[:fq]).to eq ['{!term f=_nest_parent_}abc 123_def']
        end
      end

      it 'restricts fl to stored fields to avoid the per-component collection subquery' do
        search_builder_instance.add_hierarchy_behavior(solr_params)
        expect(solr_params[:fl]).to eq('*')
      end
    end

    context 'when the action is not hierarchy' do
      before do
        allow(context).to receive(:action_name).and_return('index')
      end

      it 'does not override fl' do
        search_builder_instance.add_hierarchy_behavior(solr_params)
        expect(solr_params).not_to have_key(:fl)
      end
    end
  end

  describe '#add_highlighting' do
    it 'enables highlighting' do
      expect(search_builder_instance.add_highlighting(solr_params)).to include('hl' => true)
    end
  end

  describe '#add_grouping' do
    context 'when group is selected' do
      let(:user_params) { { group: 'true' } }

      it 'adds grouping params' do
        expect(search_builder_instance.add_grouping(solr_params)).to include(Arclight::Engine.config.catalog_controller_group_query_params)
      end
    end

    context 'when group is not selected' do
      it 'enables highlighting' do
        expect(search_builder_instance.add_grouping(solr_params)).not_to include(
          group: true
        )
      end
    end
  end

  describe '#add_group_sort' do
    let(:solr_params) { { group: true, sort: 'score desc, sort_isi asc, title_sort asc' } }

    context 'when grouped results sorted by relevance have no query' do
      it 'sorts each group in component order, with the collection last' do
        expect(search_builder_instance.add_group_sort(solr_params)).to include('group.sort' => 'map(sort_isi,0,0,2147483647) asc')
      end
    end

    context 'when there is a query' do
      let(:user_params) { { q: 'alpha' } }

      it 'keeps the relevance order within each group' do
        expect(search_builder_instance.add_group_sort(solr_params)).not_to include('group.sort')
      end
    end

    context 'when there is an advanced search query' do
      let(:user_params) { { clause: { '0' => { field: 'keyword', query: 'alpha' } } } }

      it 'keeps the relevance order within each group' do
        expect(search_builder_instance.add_group_sort(solr_params)).not_to include('group.sort')
      end
    end

    context 'when sorted by something other than relevance' do
      let(:solr_params) { { group: true, sort: 'title_sort asc' } }

      it 'leaves the sort alone' do
        expect(search_builder_instance.add_group_sort(solr_params)).not_to include('group.sort')
      end
    end

    context 'when results are not grouped' do
      let(:solr_params) { { sort: 'score desc, sort_isi asc, title_sort asc' } }

      it 'does nothing' do
        expect(search_builder_instance.add_group_sort(solr_params)).not_to include('group.sort')
      end
    end
  end
end
