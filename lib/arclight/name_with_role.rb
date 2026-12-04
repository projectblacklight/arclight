# frozen_string_literal: true

module Arclight
  ##
  # Plain ruby class to model serializing/deserializing a name (e.g. persname,
  # corpname, famname) along with the value of its role attribute, which is
  # often a MARC relator code (https://www.loc.gov/marc/relators/relaterm.html)
  class NameWithRole
    attr_reader :name, :role

    # Build from an EAD name element, extracting text the same way traject's
    # extract_xpath does so that the name matches the indexed facet values.
    def self.from_node(node)
      new(name: text_of(node), role: node['role'].presence)
    end

    # Build from an EAD origination element. The name is the text of the whole
    # origination, matching the indexed creator facet values, and the role comes
    # from the name element it wraps.
    def self.from_origination(node)
      new(name: text_of(node), role: node.xpath('./*/@role').map(&:value).find(&:present?))
    end

    def self.text_of(node)
      node.xpath('.//text()').map(&:text).grep_v(/\A\s+\z/).join(' ')
    end
    private_class_method :text_of

    def self.from_json(json)
      data = JSON.parse(json)
      new(name: data['name'], role: data['role'])
    end

    def initialize(name:, role: nil)
      @name = name
      @role = role
    end

    # The human readable label for a MARC relator code, or the raw role value
    # when it isn't a known code
    def role_label
      return if role.nil?

      I18n.t(role, scope: 'arclight.marc_relators', default: role)
    end

    def to_json(*)
      { name: name, role: role }.compact.to_json
    end

    def ==(other)
      other.is_a?(self.class) && name == other.name && role == other.role
    end
    alias eql? ==

    def hash
      [name, role].hash
    end
  end
end
