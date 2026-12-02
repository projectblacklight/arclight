# frozen_string_literal: true

module Arclight
  ##
  # A single ancestor of a document (the collection or a component),
  # as shown in breadcrumbs
  class Parent
    attr_reader :id, :label, :eadid, :level

    def initialize(id:, label:, eadid:, level:)
      @id = id
      @label = label
      @eadid = eadid
      @level = level
    end

    def collection?
      level == 'collection'
    end
  end
end
