# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::NameWithRole do
  subject(:instance) { described_class.new(name: 'Bingham, Sallie', role: 'col') }

  describe '.from_node' do
    let(:node) do
      Nokogiri::XML(<<~XML).root
        <persname role="col" source="ingest">
          Bingham, <emph>Sallie</emph>
        </persname>
      XML
    end

    it 'extracts the name text the same way as the indexed name fields' do
      expect(described_class.from_node(node).name).to eq "\n  Bingham,  Sallie"
    end

    it 'extracts the role attribute' do
      expect(described_class.from_node(node).role).to eq 'col'
    end

    context 'without a role attribute' do
      let(:node) { Nokogiri::XML('<persname>Bingham, Sallie</persname>').root }

      it 'has no role' do
        expect(described_class.from_node(node).role).to be_nil
      end
    end

    context 'with an empty role attribute' do
      let(:node) { Nokogiri::XML('<persname role="">Bingham, Sallie</persname>').root }

      it 'has no role' do
        expect(described_class.from_node(node).role).to be_nil
      end
    end
  end

  describe '.from_origination' do
    let(:node) do
      Nokogiri::XML(<<~XML).root
        <origination label="Creator"><persname role="col">Bingham, Sallie</persname> <corpname>Duke University</corpname></origination>
      XML
    end

    it 'uses the text of the whole origination as the name, the same way as the indexed creator fields' do
      expect(described_class.from_origination(node).name).to eq 'Bingham, Sallie Duke University'
    end

    it 'takes the role from the name element it wraps' do
      expect(described_class.from_origination(node).role).to eq 'col'
    end

    context 'with an origination that is only text' do
      let(:node) { Nokogiri::XML('<origination>Bingham, Sallie</origination>').root }

      it 'has the text as the name and no role' do
        expect(described_class.from_origination(node)).to eq described_class.new(name: 'Bingham, Sallie')
      end
    end
  end

  describe '#role_label' do
    it 'looks up the label for a MARC relator code' do
      expect(instance.role_label).to eq 'collector'
    end

    context 'with a role that is not a MARC relator code' do
      subject(:instance) { described_class.new(name: 'Bingham, Sallie', role: 'Donor of the papers') }

      it 'is the raw role value' do
        expect(instance.role_label).to eq 'Donor of the papers'
      end
    end

    context 'without a role' do
      subject(:instance) { described_class.new(name: 'Bingham, Sallie') }

      it 'is nil' do
        expect(instance.role_label).to be_nil
      end
    end
  end

  describe '#to_json' do
    it 'serializes the name and role' do
      expect(JSON.parse(instance.to_json)).to eq('name' => 'Bingham, Sallie', 'role' => 'col')
    end

    context 'without a role' do
      subject(:instance) { described_class.new(name: 'Bingham, Sallie') }

      it 'omits the role' do
        expect(JSON.parse(instance.to_json)).to eq('name' => 'Bingham, Sallie')
      end
    end
  end

  describe '#==' do
    it 'is true for the same name and role' do
      expect(instance).to eq described_class.new(name: 'Bingham, Sallie', role: 'col')
    end

    it 'is false for a different role' do
      expect(instance).not_to eq described_class.new(name: 'Bingham, Sallie')
    end

    it 'is false for an object of another class' do
      expect(instance).not_to eq 'Bingham, Sallie'
    end
  end

  describe '#hash' do
    it 'lets equal instances be deduplicated' do
      expect([instance, described_class.new(name: 'Bingham, Sallie', role: 'col')].uniq).to eq [instance]
    end
  end

  describe '.from_json' do
    it 'round trips a serialized instance' do
      expect(described_class.from_json(instance.to_json)).to eq instance
    end
  end
end
