# frozen_string_literal: true

module Arclight
  ##
  # The ancestors of a document, built from the parent ids, labels and levels
  # indexed with it, from the collection down to the immediate parent
  class Parents
    attr_reader :ids, :labels, :levels

    def initialize(ids:, labels:, eadid:, levels:)
      @ids = ids
      @labels = labels
      @eadid = eadid
      @levels = levels
    end

    def eadid
      Arclight::NormalizedId.new(@eadid).to_s
    end

    ##
    # @return [Array[Arclight::Parent]]
    def as_parents
      ids.map.with_index { |id, idx| Arclight::Parent.new(id: id, label: labels[idx], eadid: eadid, level: levels[idx]) }
    end

    ##
    # @param [SolrDocument] document
    def self.from_solr_document(document)
      ids = document.parent_ids
      labels = document.parent_labels
      eadid = document.eadid
      levels = document.parent_levels
      new(ids: ids, labels: labels, eadid: eadid, levels: levels)
    end
  end
end
