# frozen_string_literal: true

module Arclight
  # Controller for our /repositories index page
  class RepositoriesController < ApplicationController
    def index
      @repositories = Arclight::Repository.all
      load_collection_counts
    end

    def show
      @repository = Arclight::Repository.find_by!(slug: params.expect(:id))
      search_service = Blacklight.repository_class.new(blacklight_config)
      # Finding aids' top-level documents only (see Arclight::Catalog.add_collections_filter)
      @response = search_service.search(
        q: 'component_level_isim:0',
        fq: "{!term f=repository_ssim}#{@repository.name}",
        rows: 100
      )
      @collections = @response.documents
    end

    private

    def load_collection_counts
      counts = fetch_collection_counts
      @repositories.each do |repository|
        repository.collection_count = counts[repository.name] || 0
      end
    end

    def fetch_collection_counts
      search_service = Blacklight.repository_class.new(blacklight_config)
      # Finding aids' top-level documents only (see Arclight::Catalog.add_collections_filter)
      results = search_service.search(
        q: 'component_level_isim:0',
        'facet.field': 'repository_ssim',
        rows: 0
      )
      Hash[*results.facet_fields['repository_ssim']]
    end
  end
end
