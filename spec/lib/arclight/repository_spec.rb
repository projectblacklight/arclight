# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::Repository do
  let(:repo) { described_class.find_by(slug: 'sample') }

  describe '.all' do
    it 'loads every repository from the YAML file' do
      expect(described_class.all.map(&:slug)).to include 'sample', 'nlm', 'sul-spec'
    end
  end

  describe '.find_by' do
    context 'with a slug' do
      it 'returns the matching repository' do
        expect(described_class.find_by(slug: 'sample').slug).to eq 'sample'
      end

      it 'returns nil when there is no match' do
        expect(described_class.find_by(slug: 'not_there')).to be_nil
      end

      it 'raises an error when the slug is nil' do
        expect { described_class.find_by(slug: nil) }.to raise_error(ArgumentError)
      end
    end

    context 'with a name' do
      it 'returns the matching repository' do
        expect(described_class.find_by(name: 'My Repository').slug).to eq 'sample'
      end

      it 'returns nil when there is no match' do
        expect(described_class.find_by(name: 'not_there')).to be_nil
      end

      it 'raises an error when the name is nil' do
        expect { described_class.find_by(name: nil) }.to raise_error(ArgumentError)
      end
    end
  end

  describe '.find_by!' do
    context 'with a slug' do
      it 'returns the matching repository' do
        expect(described_class.find_by!(slug: 'sample').slug).to eq 'sample'
      end

      it 'raises an error when there is no match' do
        expect { described_class.find_by!(slug: 'not_there') }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context 'with a name' do
      it 'returns the matching repository' do
        expect(described_class.find_by!(name: 'My Repository').slug).to eq 'sample'
      end

      it 'raises an error when there is no match' do
        expect { described_class.find_by!(name: 'not_there') }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end
  end

  describe '#method_missing' do
    context 'with attributes loaded from the YAML file' do
      it 'reads the configured values' do
        expect(repo).to have_attributes(
          name: 'My Repository',
          visit_note: 'Containers are stored offsite and must be pages 2 to 3 days in advance',
          description: 'Lorem ipsum',
          thumbnail_url: 'http://example.com/thumbnail_ABC.jpg'
        )
      end
    end

    context 'with a custom attribute' do
      let(:repo) { described_class.new(curators_note: 'hey') }

      it 'reads the value' do
        expect(repo.curators_note).to eq 'hey'
      end
    end
  end

  describe '#contact' do
    it 'is html safe' do
      expect(repo.contact).to be_html_safe
    end
  end

  describe '#location' do
    it 'is html safe' do
      expect(repo.location).to be_html_safe
    end
  end

  describe '#request_config_present?' do
    before { allow(Arclight.deprecation).to receive(:deprecation_warning) }

    it 'is true when request types are configured' do
      expect(repo.request_config_present?).to be true
    end

    it 'is deprecated' do
      repo.request_config_present?
      expect(Arclight.deprecation).to have_received(:deprecation_warning).with(:request_config_present?, anything)
    end
  end

  describe '#request_config_present_for_type?' do
    it 'is true for a configured type' do
      expect(repo.request_config_present_for_type?('google_form')).to be true
    end

    it 'is false for a type that is not configured' do
      expect(repo.request_config_present_for_type?('fake_type')).to be false
    end
  end

  describe '#request_config_for_type' do
    context 'with the repositories.yml template for the generator' do
      let(:repositories_yml_template_file) do
        Arclight::Engine.root.join('lib/generators/arclight/templates/config/repositories.yml')
      end
      let(:repo) { described_class.find_by(slug: 'nlm', yaml_file: repositories_yml_template_file) }

      it 'reads the new-style request_types config' do
        raw_yaml_hash = YAML.safe_load_file(repositories_yml_template_file)
        expect(repo.request_config_for_type('google_form')['request_url'])
          .to eq raw_yaml_hash['nlm']['request_types']['google_form']['request_url']
      end
    end
  end

  describe '#available_request_types' do
    context 'with request types configured' do
      it 'returns a list' do
        expect(repo.available_request_types).to eq ['google_form']
      end
    end

    context 'with no request types configured' do
      let(:repo) { described_class.find_by(slug: 'sample-noreq') }

      it 'returns an empty array' do
        expect(repo.available_request_types).to eq []
      end
    end
  end
end
