# frozen_string_literal: true

require 'logger'
require 'erb'
require 'traject'
require 'traject/nokogiri_reader'
require 'traject_plus'
require 'traject_plus/macros'
require 'arclight/loader'
require 'active_model/conversion' ## Needed for Arclight::Repository
require 'active_support/core_ext/array/wrap'

# rubocop:disable-next Style/MixinUsage
extend TrajectPlus::Macros

settings do
  # provide 'root' # the root EAD collection indexing context
  # provide 'parent' # the immediate parent's indexing context (top-level document or component), not the full ancestor chain
  # provide 'counter' # a global component counter to provide a global sort order for nested components
  # provide 'depth' # the current nesting depth of the component
  provide 'component_traject_config', __FILE__
  provide 'date_normalizer', 'Arclight::NormalizedDate'
  provide 'year_range', 'Arclight::YearRange'
  provide 'title_normalizer', 'Arclight::NormalizedTitle'
  provide 'whitespace_normalizer', 'Arclight::NormalizedWhitespace'
  provide 'reader_class_name', 'Arclight::Traject::EadReader'
  provide 'logger', Logger.new($stderr)
  provide 'component_identifier_format', '%<root_id>s_%<ref_id>s'
end

NAME_ELEMENTS = %w[corpname famname name persname].freeze

SEARCHABLE_NOTES_FIELDS = %w[
  accessrestrict
  accruals
  acqinfo
  altformavail
  appraisal
  arrangement
  bibliography
  bioghist
  custodhist
  fileplan
  note
  odd
  originalsloc
  otherfindaid
  phystech
  prefercite
  processinfo
  relatedmaterial
  scopecontent
  separatedmaterial
  userestrict
].freeze

DID_SEARCHABLE_NOTES_FIELDS = %w[
  abstract
  materialspec
  physloc
  note
].freeze

# ==================
# Component elements
#
# NOTE: All fields should be stored in Solr
# ==================
to_field 'ref_ssi' do |record, accumulator, context|
  next if context.output_hash['ref_ssi']

  accumulator << if record.attribute('id').blank?
                   strategy = Arclight::MissingIdStrategy.selected
                   hexdigest = strategy.new(record).to_hexdigest
                   parent_id = settings[:parent].output_hash['id'].first
                   root_id = settings[:root].output_hash['id'].first
                   logger.warn('MISSING ID WARNING') do
                     [
                       "A component in #{parent_id} did not have an ID so one was minted using the #{strategy} strategy.",
                       "The ID of this document will be #{root_id}#{hexdigest}."
                     ].join(' ')
                   end
                   record['id'] = hexdigest
                   hexdigest
                 else
                   record.attribute('id')&.value&.strip&.gsub('.', '-') # rubocop:disable Style/SafeNavigationChainLength
                 end
end
to_field 'ref_ssm' do |_record, accumulator, context|
  accumulator.concat context.output_hash['ref_ssi']
end

to_field 'id' do |_record, accumulator, context|
  next if context.output_hash['id']

  data = {
    root_id: settings[:root].output_hash['id']&.first,
    ref_id: context.output_hash['ref_ssi']&.first
  }

  accumulator << (settings[:component_identifier_format] % data)
end

to_field 'title_filing_ssi', extract_xpath('./did/unittitle'), first_only
to_field 'title_ssm', extract_xpath('./did/unittitle')
to_field 'title_html_ssm', extract_xpath('./did/unittitle', to_text: false) do |_record, accumulator|
  accumulator.map!(&:to_html)
end
to_field 'title_tesim', extract_xpath('./did/unittitle')

to_field 'normalized_date_ssm' do |record, accumulator|
  accumulator << settings['date_normalizer'].constantize.new(record.xpath('./did/unitdate')).to_s
end

to_field 'normalized_title_ssm' do |_record, accumulator, context|
  title = context.output_hash['title_ssm']&.first
  date = context.output_hash['normalized_date_ssm']&.first
  accumulator << settings['title_normalizer'].constantize.new(title, date).to_s
end

to_field 'normalized_title_html_ssm' do |_record, accumulator, context|
  title = context.output_hash['title_html_ssm']&.first
  date = context.output_hash['normalized_date_ssm']&.first
  date = ERB::Util.html_escape(date)
  accumulator << settings['title_normalizer'].constantize.new(title, date).to_s
end

to_field 'component_level_isim' do |_record, accumulator|
  accumulator << (settings[:depth] || 1)
end

# The following parent ID and title arrays describe all ancestors, ordered
# from the finding aid's top-level document to the immediate parent, excluding self.
# Copy the immediate parent's ancestor chain, then append the parent itself.
# Corresponding positions describe the same ancestor. The top-level document has
# no ancestor fields. Unlike these arrays, settings[:parent] is one indexing
# context and Solr's _nest_parent_ identifies only the immediate parent.
to_field 'parent_ids_ssim' do |_record, accumulator, _context|
  accumulator.concat(settings[:parent].output_hash['parent_ids_ssim'] || [])
  accumulator.concat settings[:parent].output_hash['id']
end

to_field 'parent_unittitles_ssm' do |_rec, accumulator, _context|
  accumulator.concat(settings[:parent].output_hash['parent_unittitles_ssm'] || [])
  accumulator.concat settings[:parent].output_hash['normalized_title_ssm'] || []
end

# Formatted copy of the ancestor titles, preserving their order.
to_field 'parent_unittitles_html_ssm' do |_record, accumulator, _context|
  accumulator.concat(settings[:parent].output_hash['parent_unittitles_html_ssm'] || [])
  accumulator.concat settings[:parent].output_hash['normalized_title_html_ssm'] || []
end

# Searchable copy of the ancestor titles, preserving their order.
to_field 'parent_unittitles_tesim' do |_record, accumulator, context|
  accumulator.concat context.output_hash['parent_unittitles_ssm']
end

to_field 'unitid_ssm', extract_xpath('./did/unitid')
to_field 'repository_ssim' do |_record, accumulator, _context|
  accumulator << settings[:root].clipboard[:repository]
end

to_field 'collection_ssim' do |_record, accumulator, _context|
  accumulator.concat settings[:root].output_hash['normalized_title_ssm']
end

# This accumulates direct text from a physdesc, ignoring child elements handled elsewhere
to_field 'physdesc_tesim', extract_xpath('./did/physdesc', to_text: false) do |_record, accumulator|
  accumulator.map! do |element|
    physdesc = []
    element.children.map do |child|
      next if child.instance_of?(Nokogiri::XML::Element)

      physdesc << child.text&.strip unless child.text&.strip&.empty?
    end.flatten
    physdesc.join(' ') unless physdesc.empty?
  end
end

to_field 'extent_ssm' do |record, accumulator|
  physdescs = record.xpath('./did/physdesc')
  extents_per_physdesc = physdescs.map do |physdesc|
    extents = physdesc.xpath('./extent').map { |e| e.text.strip }
    # Join extents within the same physdesc with an empty string
    extents.join(' ') unless extents.empty?
  end

  # Add each physdesc separately to the accumulator
  accumulator.concat(extents_per_physdesc)
end

to_field 'extent_tesim' do |_record, accumulator, context|
  accumulator.concat context.output_hash['extent_ssm'] || []
end

to_field 'physfacet_tesim', extract_xpath('./did/physdesc/physfacet')
to_field 'dimensions_tesim', extract_xpath('./did/physdesc/dimensions')

to_field 'indexes_html_tesm', extract_xpath('./index', to_text: false)
to_field 'indexes_tesim', extract_xpath('./index')

to_field 'creator_ssim', extract_xpath('./did/origination')
to_field 'creators_with_roles_ssm', extract_xpath('./did/origination', to_text: false) do |_record, accumulator|
  accumulator.map! { |node| Arclight::NameWithRole.from_origination(node).to_json }
end
to_field 'creator_sort' do |record, accumulator|
  accumulator << record.xpath('./did/origination').map(&:text).join(', ')
end
to_field 'has_online_content_ssim', extract_xpath('.//dao|.//daogrp') do |_record, accumulator|
  accumulator.replace([accumulator.any?])
end
to_field 'child_component_count_isi' do |record, accumulator|
  accumulator << record.xpath('c|c01|c02|c03|c04|c05|c06|c07|c08|c09|c10|c11|c12').count
end

to_field 'ref_ssm' do |record, accumulator|
  accumulator << record.attribute('id')
end

to_field 'level_ssm' do |record, accumulator|
  level = record.attribute('level')&.value
  other_level = record.attribute('otherlevel')&.value
  accumulator << Arclight::LevelLabel.new(level, other_level).to_s
end

to_field 'level_ssim' do |_record, accumulator, context|
  accumulator.concat context.output_hash.fetch('level_ssm', [])
end

to_field 'sort_isi' do |_record, accumulator, _context|
  accumulator.replace([settings[:counter].increment])
end

# Get all <accessrestrict> notes from the nearest ancestor with any, including the collection.
to_field 'parent_access_restrict_tesm' do |record, accumulator|
  accumulator.concat Array
    .wrap(record.xpath('(./ancestor::*[accessrestrict])[last()]/accessrestrict/*[local-name()!="head"]')
    .map(&:text))
end

# Get all <userestrict> notes from the nearest ancestor with any, including the collection.
to_field 'parent_access_terms_tesm' do |record, accumulator|
  accumulator.concat Array
    .wrap(record.xpath('(./ancestor::*[userestrict])[last()]/userestrict/*[local-name()!="head"]')
    .map(&:text))
end

# Each <dao>, and each <daoloc> in a <daogrp>, is indexed as a separate digital object,
# so which files belong to the same <daogrp> isn't kept.
# TODO: index the files in a <daogrp> as a group instead of a flat list
to_field 'digital_objects_ssm', extract_xpath('./dao|./did/dao|./daogrp/daoloc|./did/daogrp/daoloc', to_text: false) do |_record, accumulator|
  accumulator.map! do |element|
    label = element.attributes['title']&.value.presence ||
            element.xpath('parent::daogrp/@title').text.presence ||
            element.xpath('daodesc/p').map(&:text).join(' ').presence ||
            element.xpath('parent::daogrp/daodesc/p').map(&:text).join(' ')

    href = (element.attributes['href'] || element.attributes['xlink:href'])&.value
    role = element.attributes['role']&.value

    Arclight::DigitalObject.new(label: label, href: href, role: role).to_json
  end
end

to_field 'date_range_isim', extract_xpath('./did/unitdate/@normal', to_text: false) do |_record, accumulator|
  accumulator.replace settings['year_range'].constantize.new(accumulator.map(&:to_s)).years
end

NAME_ELEMENTS.map do |selector|
  to_field 'names_ssim', extract_xpath("./controlaccess/#{selector}"), unique
  to_field 'names_ssim', extract_xpath(".//#{selector}"), unique
  to_field "#{selector}_ssim", extract_xpath(".//#{selector}")
end

# A name can appear more than once in a component (e.g. in both <origination> and <controlaccess>),
# so keep only one of each name and role pair
to_field 'names_with_roles_ssm' do |record, accumulator|
  nodes = NAME_ELEMENTS.flat_map { |selector| record.xpath(".//#{selector}") }
  accumulator.concat nodes.map { |node| Arclight::NameWithRole.from_node(node) }.uniq.map(&:to_json)
end

to_field 'geogname_ssim', extract_xpath('./controlaccess/geogname')
to_field 'geogname_ssm', extract_xpath('./controlaccess/geogname')
to_field 'places_ssim', extract_xpath('./controlaccess/geogname')

to_field 'access_subjects_ssim', extract_xpath('./controlaccess', to_text: false) do |_record, accumulator|
  accumulator.map! do |element|
    %w[subject function occupation genreform].map do |selector|
      element.xpath(".//#{selector}").map(&:text)
    end
  end.flatten!
end

to_field 'access_subjects_ssm' do |_record, accumulator, context|
  accumulator.concat(context.output_hash.fetch('access_subjects_ssim', []))
end

to_field 'acqinfo_ssim', extract_xpath('./acqinfo/*[local-name()!="head"]')
to_field 'acqinfo_ssim', extract_xpath('./descgrp/acqinfo/*[local-name()!="head"]')

to_field 'language_ssim', extract_xpath('./did/langmaterial')
to_field 'containers_ssim' do |record, accumulator|
  record.xpath('./did/container').each do |node|
    accumulator << Arclight::ContainerLabel.new(node).to_s
  end
end

SEARCHABLE_NOTES_FIELDS.map do |selector|
  to_field "#{selector}_html_tesm", extract_xpath("./#{selector}/*[local-name()!='head']", to_text: false)
  to_field "#{selector}_heading_ssm", extract_xpath("./#{selector}/head")
  to_field "#{selector}_tesim", extract_xpath("./#{selector}/*[local-name()!='head']")
end
DID_SEARCHABLE_NOTES_FIELDS.map do |selector|
  to_field "#{selector}_html_tesm", extract_xpath("./did/#{selector}", to_text: false)
  to_field "#{selector}_tesim", extract_xpath("./did/#{selector}")
end

# =============================
# Each component child document
# <c> <c01> <c12>
# =============================

to_field 'components' do |record, accumulator, context|
  child_components = record.xpath('c|c01|c02|c03|c04|c05|c06|c07|c08|c09|c10|c11|c12')
  component_indexer = Traject::Indexer::NokogiriIndexer.new.tap do |i|
    i.settings do
      provide :parent, context
      provide :root, context.settings[:root]
      provide :counter, context.settings[:counter]
      provide :depth, context.settings[:depth].to_i + 1
      provide :component_traject_config, context.settings[:component_traject_config]
      provide :component_identifier_format, context.settings[:component_identifier_format]
    end

    i.load_config_file(context.settings[:component_traject_config])
  end

  child_components.each do |child_component|
    output = component_indexer.map_record(child_component)
    accumulator << output if output.keys.any?
  end
end
