# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::RepositoriesController do
  routes { Arclight::Engine.routes }
  before do
    ENV['REPOSITORY_FILE'] = 'spec/fixtures/config/repositories.yml'
  end

  describe '#index' do
    it 'displays the repositories' do
      get :index
      expect(response).to be_successful
    end

    it 'assigns the view variable' do
      get :index
      repos = controller.instance_variable_get(:@repositories)
      expect(repos).to be_an(Array)
      expect(repos.first).to be_an(Arclight::Repository)
      expect(repos.size).to eq 5
    end

    it 'counts top-level documents, not components whose level is "collection"' do
      get :index
      sample = controller.instance_variable_get(:@repositories).find { |repo| repo.slug == 'sample' }
      expect(sample.collection_count).to eq 4
    end
  end

  describe '#show' do
    it 'looks up the repository detail page' do
      get :show, params: { id: 'nlm' }
      repo = controller.instance_variable_get(:@repository)
      expect(repo).to be_an(Arclight::Repository)
      expect(repo.slug).to eq 'nlm'
      collections = controller.instance_variable_get(:@collections)
      expect(collections.first).to be_an(SolrDocument)
      expect(collections.find { |c| c.id == 'aoa271' }.unitid).to eq 'MS C 271'
    end

    it 'lists top-level documents, not components whose level is "collection"' do
      get :show, params: { id: 'sample' }
      ids = controller.instance_variable_get(:@collections).map(&:id)
      expect(ids).to include 'nested-collection-level'
      expect(ids).not_to include 'nested-collection-level_aspace_ncl_inner'
    end

    it 'raises RecordNotFound if non-registered slug' do
      expect { get :show, params: { id: 'not-registered' } }.to raise_error(
        ActiveRecord::RecordNotFound
      )
    end
  end
end
