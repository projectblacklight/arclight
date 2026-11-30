# frozen_string_literal: true

module Arclight
  ##
  # One ancestor of a document within its finding aid
  class Parent
    attr_reader :id, :label, :eadid

    # @param root [Boolean] whether this ancestor is the finding aid's
    #   top-level document
    def initialize(id:, label:, eadid:, root:)
      @id = id
      @label = label
      @eadid = eadid
      @root = root
    end

    # Whether this ancestor is the finding aid's top-level document. This is
    # based on its position, not its level of description.
    def collection?
      @root
    end
  end
end
