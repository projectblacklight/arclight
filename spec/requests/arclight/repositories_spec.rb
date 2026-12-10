# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Repositories' do
  describe 'GET /repositories' do
    it 'lists every configured repository' do
      get '/repositories'

      expect(response).to be_successful
      expect(response.body).to have_css('.al-repository', count: 5)
    end

    it 'counts top-level documents, not components whose level is "collection"' do
      get '/repositories'

      expect(response.body).to have_css('.al-repository:has(a[href="/repositories/sample"]) .al-repository-extra',
                                        text: '4 collections')
    end
  end

  describe 'GET /repositories/:id' do
    it "lists the repository's collections" do
      get '/repositories/nlm'

      expect(response).to be_successful
      expect(response.body).to have_css('h1', text: 'National Library of Medicine. History of Medicine Division')
      expect(response.body).to have_css('.al-collection-id', text: 'MS C 271')
    end

    it 'lists top-level documents, not components whose level is "collection"' do
      get '/repositories/sample'

      expect(response.body).to have_link(href: '/catalog/nested-collection-level')
      expect(response.body).to have_no_link(href: '/catalog/nested-collection-level_aspace_ncl_inner')
    end

    context 'with an unregistered slug' do
      it 'responds with not found' do
        get '/repositories/not-registered'

        expect(response).to have_http_status(:not_found)
      end
    end

    context 'when the repository name contains Solr query syntax' do
      let(:repository) do
        Arclight::Repository.new(Arclight::Repository.find_by(slug: 'sample').attributes.merge(name: 'My Repository" level_ssim:"Collection'))
      end

      before do
        allow(Arclight::Repository).to receive(:find_by!).with(slug: 'sample').and_return(repository)
      end

      it 'lists only collections whose repository name matches literally' do
        get '/repositories/sample'

        expect(response.body).not_to include('al-document-title-bar')
      end
    end
  end
end
