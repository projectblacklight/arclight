# frozen_string_literal: true

module Arclight
  ##
  # A document's ancestors within its finding aid, starting with the finding
  # aid's top-level document
  class Parents
    attr_reader :ids, :labels

    def initialize(ids:, labels:, eadid:)
      @ids = ids
      @labels = labels
      @eadid = eadid
    end

    def eadid
      Arclight::NormalizedId.new(@eadid).to_s
    end

    ##
    # @return [Array[Arclight::Parent]]
    def as_parents
      ids.map.with_index do |id, idx|
        Arclight::Parent.new(id: id, label: labels[idx], eadid: eadid, root: idx.zero?)
      end
    end

    ##
    # @param [SolrDocument] document
    def self.from_solr_document(document)
      new(ids: document.parent_ids, labels: document.parent_labels, eadid: document.eadid)
    end
  end
end
