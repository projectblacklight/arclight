# frozen_string_literal: true

module Arclight
  ##
  # All ancestors of a document, built from the IDs and labels indexed with it.
  # Ordered from the finding aid's top-level document to the immediate parent,
  # excluding the document itself. The top-level document has no ancestors.
  # Values at the same index in ids and labels describe the same ancestor.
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
    # Returns indexed ancestor metadata in top-level-to-immediate-parent order.
    #
    # @return [Array<Arclight::Parent>] empty when there are no ancestors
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
