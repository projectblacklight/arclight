# frozen_string_literal: true

module Arclight
  ##
  # Plain ruby class to model serializing/deserializing digital object data
  class DigitalObject
    attr_reader :label, :href, :role

    def initialize(label:, href:, role: nil)
      @label = label.presence || href
      @href = href
      @role = role.presence
    end

    def to_json(*)
      { label: label, href: href, role: role }.to_json
    end

    def self.from_json(json)
      object_data = JSON.parse(json)
      new(label: object_data['label'], href: object_data['href'], role: object_data['role'])
    end

    def ==(other)
      href == other.href && label == other.label && role == other.role
    end
  end
end
