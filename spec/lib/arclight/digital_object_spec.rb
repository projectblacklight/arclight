# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::DigitalObject do
  subject(:instance) do
    described_class.new(label: 'An object label', href: 'https://example.com/an-object-href')
  end

  let(:with_role) do
    described_class.new(label: 'An object label', href: 'https://example.com/an-object-href', role: 'image-master')
  end

  describe 'role' do
    it 'defaults to nil when not given' do
      expect(instance.role).to be_nil
    end

    it 'stores the role when given' do
      expect(with_role.role).to eq 'image-master'
    end

    it 'normalizes a blank role to nil' do
      blank_role = described_class.new(label: 'An object label', href: 'https://example.com/an-object-href', role: '')
      expect(blank_role.role).to be_nil
    end
  end

  describe 'label' do
    let(:empty_label) do
      described_class.new(label: '', href: 'https://example.com/an-object-href')
    end

    it 'uses href if label is blank' do
      expect(empty_label.href).to eq 'https://example.com/an-object-href'
    end
  end

  describe '#to_json' do
    it 'returns a json serialization of the object' do
      json = JSON.parse(instance.to_json)
      expect(json).to be_a Hash
      expect(json['label']).to eq 'An object label'
    end

    it 'includes role as null when absent' do
      json = JSON.parse(instance.to_json)
      expect(json).to have_key('role')
      expect(json['role']).to be_nil
    end

    it 'includes the role when present' do
      json = JSON.parse(with_role.to_json)
      expect(json['role']).to eq 'image-master'
    end
  end

  describe "#{described_class}.from_json" do
    it 'returns an instance of the class given the parsed json' do
      deserialized = described_class.from_json(instance.to_json)
      expect(deserialized).to be_a described_class
      expect(deserialized.label).to eq 'An object label'
    end

    it 'round-trips the role' do
      deserialized = described_class.from_json(with_role.to_json)
      expect(deserialized.role).to eq 'image-master'
    end

    it 'handles JSON stored before role existed' do
      legacy_json = { label: 'An object label', href: 'https://example.com/an-object-href' }
      deserialized = described_class.from_json(legacy_json.to_json)
      expect(deserialized.role).to be_nil
    end
  end

  describe '==' do
    let(:dissimilar) do
      described_class.new(label: 'A different label', href: 'https://example.com/an-object-href')
    end

    let(:similar) do
      described_class.new(label: 'An object label', href: 'https://example.com/an-object-href')
    end

    it 'is true when href and label are similar' do
      expect(instance).not_to eq dissimilar
    end

    it 'is false when objects have dissimilar labels' do
      expect(instance).to eq similar
    end

    it 'is false when only the role differs' do
      expect(instance).not_to eq with_role
    end
  end
end
