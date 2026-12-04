# frozen_string_literal: true

require 'spec_helper'
require 'arclight/container_label'

RSpec.describe Arclight::ContainerLabel do
  subject(:container_label) { described_class.new(node).to_s }

  let(:node) { Nokogiri::XML(xml).root }

  context 'with a type' do
    let(:xml) { '<container type="box">1</container>' }

    it { is_expected.to eq 'box 1' }
  end

  context 'without a type' do
    let(:xml) { '<container>1</container>' }

    it { is_expected.to eq '1' }
  end
end
