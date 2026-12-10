# frozen_string_literal: true

module Arclight
  # Render digital object links for a document
  class EmbedComponent < ViewComponent::Base
    def initialize(presenter:, document_counter: nil, **kwargs) # rubocop:disable Lint/UnusedMethodArgument
      super()

      @document = presenter.document
      @presenter = presenter
    end

    def render?
      resources.any?
    end

    def embeddable_resources
      resources.first(1).select { |object| embeddable?(object) }
    end

    def linked_resources
      resources - embeddable_resources
    end

    def resources
      @resources ||= @document.digital_objects || []
    end

    def depth
      @document.parents.length || 0
    end

    def embeddable?(object)
      exclude_patterns.none? do |pattern|
        object.href =~ pattern
      end
    end

    def exclude_patterns
      Arclight::Engine.config.oembed_resource_exclude_patterns
    end

    # The text for a digital object's link
    def link_text(resource)
      link_texts[resources.index { |object| object.equal?(resource) }]
    end

    # Files from the same <daogrp> are indexed as a flat list (see the EAD traject
    # configs) and often share a label. Links with the same text are an accessibility
    # problem, so when labels repeat, add each file's role, then number any link
    # text that is still repeated.
    def link_texts
      @link_texts ||= number_repeats(resources.map { |resource| label_with_role(resource) })
    end

    # Add the role, if there is one, when another link has the same label
    def label_with_role(resource)
      return resource.label if resources_by_label[resource.label].size == 1 || resource.role.blank?

      t('arclight.views.show.digital_object_with_role', label: resource.label, role: resource.role)
    end

    # Replace any link text that appears more than once with the label and a number
    def number_repeats(texts)
      counts = Hash.new(0)
      resources.zip(texts).map do |resource, text|
        next text if texts.count(text) == 1

        t('arclight.views.show.digital_object_with_number', label: resource.label, number: counts[resource.label] += 1)
      end
    end

    def resources_by_label
      @resources_by_label ||= resources.group_by(&:label)
    end
  end
end
