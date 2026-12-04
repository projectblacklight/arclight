# frozen_string_literal: true

module Arclight
  # Override upstream to add an offset bootstrap column class. Values after the
  # first are offset to line up under the first value (offset-md-1 + col-md-3).
  class UpperMetadataLayoutComponent < Blacklight::MetadataFieldLayoutComponent
    def initialize(field:, label_class: 'col-md-3 offset-md-1', value_class: 'col-md-8', offset_class: 'offset-md-4')
      super
    end
  end
end
