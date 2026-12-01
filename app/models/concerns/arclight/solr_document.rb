# frozen_string_literal: true

module Arclight
  ##
  # Extends Blacklight::Solr::Document to provide Arclight specific behavior
  module SolrDocument
    extend ActiveSupport::Concern

    included do
      attribute :root, :string, '_root_'
      attribute :nest_path, :string, '_nest_path_'
      # Parallel arrays of ancestor IDs and titles, ordered from the finding aid's
      # top-level document to the immediate parent, excluding this document.
      # These arrays are empty for the top-level document. See #parents.
      attribute :parent_ids, :array, 'parent_ids_ssim'
      attribute :plain_parent_labels, :array, 'parent_unittitles_ssm'
      attribute :unitid, :string, 'unitid_ssm'
      attribute :extent, :array, 'extent_ssm'
      attribute :abstract, :string, 'abstract_html_tesm'
      attribute :scope, :string, 'scopecontent_html_tesm'
      attribute :creator, :string, 'creator_ssm'
      attribute :level, :string, 'level_ssm'
      attribute :terms, :string, 'userestrict_html_tesm'
      # Restrictions from the closest ancestor that has them, excluding self.
      attribute :parent_restrictions, :string, 'parent_access_restrict_tesm'
      # Terms from self or the closest ancestor that has them.
      attribute :parent_terms, :string, 'parent_access_terms_tesm'
      attribute :reference, :string, 'ref_ssm'
      attribute :plain_normalized_title, :string, 'normalized_title_ssm'
      attribute :normalized_date, :string, 'normalized_date_ssm'
      attribute :total_component_count, :string, 'total_component_count_is'
      attribute :online_item_count, :string, 'online_item_count_is'
      attribute :last_indexed, :date, 'timestamp'
    end

    # Formatted titles are for HTML display; keep the plain accessor for exports,
    # facets, form values, and other contexts that cannot contain markup.
    def normalized_title
      return ERB::Util.html_escape(plain_normalized_title) if first('normalized_title_html_ssm').blank?

      ApplicationController.helpers.render_html_tags(value: first('normalized_title_html_ssm'))
    end

    def parent_labels
      html_labels = self['parent_unittitles_html_ssm']
      return plain_parent_labels.map { |label| ERB::Util.html_escape(label) } if html_labels.blank?

      html_labels.map { |label| ApplicationController.helpers.render_html_tags(value: label) }
    end

    def repository_config
      return unless repository

      if defined?(@repository_config)
        @repository_config
      else
        @repository_config = Arclight::Repository.find_by(name: repository)
      end
    end

    # All ancestors, ordered from the finding aid's top-level document to this
    # document's immediate parent. Excludes this document; the top-level document
    # has no ancestors. Entries contain indexed metadata, not full SolrDocuments.
    # When present, #first is the top-level ancestor and #last is the immediate parent.
    # Unlike this chain, Solr's _nest_parent_ identifies only the immediate parent.
    #
    # @return [Array<Arclight::Parent>] ancestor metadata, or [] for the top-level document
    def parents
      @parents ||= Arclight::Parents.from_solr_document(self).as_parents
    end

    # Get this document's EAD ID, or fall back to the collection (especially
    # for components that may not have their own.
    def eadid
      first('ead_ssi')&.strip || collection&.first('ead_ssi')&.strip
    end

    def repository
      first('repository_ssm') || collection&.first('repository_ssm')
    end

    def repository_and_unitid
      [repository, unitid].compact.join(': ')
    end
    Arclight.deprecation.deprecate_methods(self, repository_and_unitid: 'This method is unused and will be removed')

    # @return [SolrDocument] a SolrDocument representing the EAD collection
    #   that this document belongs to
    def collection
      return self if collection?

      @collection ||= self.class.new(self['collection']&.dig('docs', 0), @response)
    end

    def collection_name
      collection&.plain_normalized_title
    end

    def collection_unitid
      collection&.unitid
    end

    def abstract_or_scope
      abstract || scope
    end

    def collection_creator
      collection&.creator
    end

    def online_content?
      first('has_online_content_ssim') == 'true'
    end

    def number_of_children
      first('child_component_count_isi') || 0
    end

    def children?
      number_of_children.positive?
    end

    def component_level
      first('component_level_isim')
    end

    # Whether this is the top-level document of a finding aid (the EAD's
    # archdesc), identified by its position in the hierarchy. This is not the
    # same as having a level of description of "collection": any component can
    # carry that level.
    def collection?
      component_level&.zero? || false
    end

    def digital_objects
      digital_objects_field = fetch('digital_objects_ssm', []).reject(&:empty?)
      return [] if digital_objects_field.blank?

      digital_objects_field.map do |object|
        Arclight::DigitalObject.from_json(object)
      end
    end

    # Creators with the values of their role attributes.
    # Falls back to names without roles for documents indexed before roles were captured.
    def creators_with_roles
      names_with_roles_from('creators_with_roles_ssm', fallback: 'creator_ssim')
    end

    # Collection-level controlaccess names with the values of their role attributes
    def names_coll_with_roles
      names_with_roles_from('names_coll_with_roles_ssm', fallback: 'names_coll_ssim')
    end

    # Names with the values of their role attributes
    def names_with_roles
      names_with_roles_from('names_with_roles_ssm', fallback: 'names_ssim')
    end

    def containers
      # NOTE: Keep uppercase characters if present, but upcase the first if not already
      containers_field = fetch('containers_ssim', []).reject(&:empty?)
      return [] if containers_field.blank?

      containers_field.map do |container|
        container.dup.sub!(/\A./, &:upcase)
      end
    end

    # @return [Array<String>] with embedded highlights using <em>...</em>
    def highlights
      highlight_field(CatalogController.blacklight_config.highlight_field)
    end

    # Factory method for constructing the Object modeling downloads
    # @return [DocumentDownloads]
    def downloads
      @downloads ||= DocumentDownloads.new(self)
    end

    def ead_file
      @ead_file ||= begin
        files = Arclight::DocumentDownloads.new(self, collection_unitid).files
        files.find do |file|
          file.type == 'ead'
        end
      end
    end

    def requestable?
      repository_config&.request_types&.any?
    end

    private

    def names_with_roles_from(field, fallback:)
      values = fetch(field, [])
      return fetch(fallback, []).map { |name| Arclight::NameWithRole.new(name: name) } if values.empty?

      values.map { |json| Arclight::NameWithRole.from_json(json) }
    end
  end
end
