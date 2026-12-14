# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::EmbedComponent, type: :component do
  subject(:component) { described_class.new(presenter: presenter) }

  let(:presenter) { instance_double(Arclight::ShowPresenter, document: document) }
  let(:document) { instance_double(SolrDocument, digital_objects: digital_objects) }

  before do
    render_inline(component)
  end

  context 'with labels that do not repeat' do
    let(:digital_objects) do
      [
        Arclight::DigitalObject.new(label: 'Diary', href: 'https://example.com/diary'),
        Arclight::DigitalObject.new(label: 'Letter', href: 'https://example.com/letter')
      ]
    end

    it 'uses the labels as they are' do
      expect(page).to have_link 'Diary', href: 'https://example.com/diary'
      expect(page).to have_link 'Letter', href: 'https://example.com/letter'
    end
  end

  context 'with repeated labels and different roles' do
    let(:digital_objects) do
      [
        Arclight::DigitalObject.new(label: 'Scrapbook', href: 'https://example.com/manifest.json', role: 'iiif-manifest'),
        Arclight::DigitalObject.new(label: 'Scrapbook', href: 'https://example.com/item', role: 'landing-page')
      ]
    end

    it 'adds the role to each link' do
      expect(page).to have_link 'Scrapbook (iiif-manifest)', href: 'https://example.com/manifest.json'
      expect(page).to have_link 'Scrapbook (landing-page)', href: 'https://example.com/item'
    end
  end

  context 'with repeated labels where only some have roles' do
    let(:digital_objects) do
      [
        Arclight::DigitalObject.new(label: 'Scrapbook', href: 'https://example.com/manifest.json', role: 'iiif-manifest'),
        Arclight::DigitalObject.new(label: 'Scrapbook', href: 'https://example.com/item'),
        Arclight::DigitalObject.new(label: 'Diary', href: 'https://example.com/diary')
      ]
    end

    it 'adds the role where there is one' do
      expect(page).to have_link 'Scrapbook (iiif-manifest)', href: 'https://example.com/manifest.json'
      expect(page).to have_link 'Scrapbook', href: 'https://example.com/item'
      expect(page).to have_link 'Diary', href: 'https://example.com/diary'
    end
  end

  context 'with repeated labels and no roles' do
    let(:digital_objects) do
      [
        Arclight::DigitalObject.new(label: 'Scrapbook', href: 'https://example.com/1'),
        Arclight::DigitalObject.new(label: 'Scrapbook', href: 'https://example.com/2')
      ]
    end

    it 'numbers each link' do
      expect(page).to have_link 'Scrapbook (1)', href: 'https://example.com/1'
      expect(page).to have_link 'Scrapbook (2)', href: 'https://example.com/2'
    end
  end

  context 'with repeated labels and the same role' do
    let(:digital_objects) do
      [
        Arclight::DigitalObject.new(label: 'Recording', href: 'https://example.com/side-a', role: 'audio-streaming'),
        Arclight::DigitalObject.new(label: 'Recording', href: 'https://example.com/side-b', role: 'audio-streaming')
      ]
    end

    it 'numbers each link' do
      expect(page).to have_link 'Recording (1)', href: 'https://example.com/side-a'
      expect(page).to have_link 'Recording (2)', href: 'https://example.com/side-b'
    end
  end

  context 'with repeated labels where some roles repeat' do
    let(:digital_objects) do
      [
        Arclight::DigitalObject.new(label: 'Recording', href: 'https://example.com/side-a', role: 'audio-streaming'),
        Arclight::DigitalObject.new(label: 'Recording', href: 'https://example.com/side-b', role: 'audio-streaming'),
        Arclight::DigitalObject.new(label: 'Recording', href: 'https://example.com/transcript', role: 'transcript')
      ]
    end

    it 'adds the role where it is unique and numbers the rest' do
      expect(page).to have_link 'Recording (1)', href: 'https://example.com/side-a'
      expect(page).to have_link 'Recording (2)', href: 'https://example.com/side-b'
      expect(page).to have_link 'Recording (transcript)', href: 'https://example.com/transcript'
    end
  end
end
