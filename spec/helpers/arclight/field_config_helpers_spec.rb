# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::FieldConfigHelpers do
  describe '#link_to_name_facet' do
    before { allow(Arclight.deprecation).to receive(:deprecation_warning) }

    it 'is deprecated' do
      helper.link_to_name_facet(value: [])
      expect(Arclight.deprecation).to have_received(:deprecation_warning).with(:link_to_name_facet, anything)
    end
  end
end
