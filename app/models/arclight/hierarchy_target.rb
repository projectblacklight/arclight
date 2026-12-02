# frozen_string_literal: true

module Arclight
  ##
  # The document that the collection hierarchy is being rendered for. It determines
  # which nodes in the hierarchy are expanded and which one is highlighted.
  #
  # This intentionally does not use Solr's `_nest_path_`, because Solr 9.11 and later
  # no longer store child positions (e.g. `/components#5/components#3`) in it.
  class HierarchyTarget
    # The only fields the hierarchy needs from the targeted document
    FIELDS = 'id,parent_ids_ssim,sort_isi'

    # Looks up the targeted document with only the fields the hierarchy needs. This
    # searches rather than using `search_service.fetch`, because the document request
    # always includes the default `fl` with its slow `collection:[subquery]`.
    #
    # @param [String] id the id of the targeted document
    # @param [Blacklight::AbstractRepository] repository
    # @return [Arclight::HierarchyTarget, nil] nil if no document has that id
    def self.find(id, repository:)
      params = {
        q: '*:*',
        defType: 'lucene',
        fq: ["{!term f=id}#{id}"],
        fl: FIELDS,
        rows: 1,
        facet: false,
        spellcheck: false
      }
      document = repository.search(params: params).documents.first
      new(document: document, repository: repository) if document
    end

    # @param [SolrDocument] document the targeted document
    # @param [Blacklight::AbstractRepository] repository used to find the target's position
    def initialize(document:, repository:)
      @document = document
      @repository = repository
      @indexes = {}
    end

    attr_reader :document

    # @param [SolrDocument] node a document in the hierarchy
    # @return [Boolean] whether the node is the targeted document
    def target?(node)
      node.id == document.id
    end

    # @param [SolrDocument] node a document in the hierarchy
    # @return [Boolean] whether the node is an ancestor of the targeted document
    def ancestor?(node)
      Array(document.parent_ids).include?(node.id)
    end

    # Components are indexed with a pre-order counter (`sort_isi`), so the children of `node`
    # whose `sort_isi` is at most the targeted document's are the child that contains (or is)
    # the targeted document plus every child before it.
    #
    # @param [SolrDocument] node a document in the hierarchy
    # @return [Integer] the position (among the node's children) of the child that
    #   contains the targeted document, or -1 if the node is not an ancestor of the target
    def index_within(node)
      return -1 unless ancestor?(node) && sort_position

      @indexes[node.id] ||= count_children_up_to_target(node) - 1
    end

    private

    attr_reader :repository

    def sort_position
      document.first('sort_isi')
    end

    def count_children_up_to_target(node)
      params = {
        q: '*:*',
        defType: 'lucene',
        fq: ["{!term f=_nest_parent_}#{node.id}", "sort_isi:[* TO #{sort_position.to_i}]"],
        fl: 'id',
        rows: 0,
        facet: false,
        spellcheck: false
      }
      repository.search(params: params).total
    end
  end
end
