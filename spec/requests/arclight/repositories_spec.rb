# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Repositories' do
  describe 'GET /repositories/:id' do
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
