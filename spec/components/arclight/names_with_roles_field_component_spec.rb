# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::NamesWithRolesFieldComponent, type: :component do
  let(:field_config) do
    Blacklight::Configuration::Field.new(key: 'creators', link_to_facet: 'creators')
  end
  let(:field) do
    instance_double(Blacklight::FieldPresenter, key: 'creators', label: 'Creators', field_config: field_config,
                                                values: values, render_field?: true)
  end
  let(:values) do
    [
      Arclight::NameWithRole.new(name: 'Bingham, Sallie', role: 'col'),
      Arclight::NameWithRole.new(name: 'Bentley, Joseph Clayton'),
      Arclight::NameWithRole.new(name: 'Bartlett, William Henry', role: 'art')
    ]
  end
  let(:rendered) do
    Capybara::Node::Simple.new(
      described_class.new(field: field, layout: Blacklight::MetadataFieldLayoutComponent, show: true)
                     .render_in(vc_test_controller.view_context)
    )
  end

  it 'links each name to the configured facet' do
    expect(rendered).to have_link 'Bingham, Sallie', href: /#{Regexp.escape({ f: { creators: ['Bingham, Sallie'] } }.to_query)}/
    expect(rendered).to have_link 'Bentley, Joseph Clayton'
  end

  it 'shows the role label only for names that have a role' do
    expect(rendered).to have_css('dd .text-muted', count: 2)
    expect(rendered).to have_css('dd .text-muted', text: 'collector')
    expect(rendered).to have_css('dd .text-muted', text: 'artist')
  end

  it 'renders the names in a single value, one per line' do
    expect(rendered).to have_css('dd', count: 1)
    expect(rendered).to have_css('dd br', count: 2)
  end

  context 'with whitespace around the indexed name' do
    let(:values) { [Arclight::NameWithRole.new(name: "Stanford\n University\n", role: 'oth')] }

    it 'trims the link text but links to the facet value as indexed' do
      expect(rendered).to have_css('dd a', exact_text: "Stanford\n University")
      expect(rendered).to have_link href: /#{Regexp.escape({ f: { creators: ["Stanford\n University\n"] } }.to_query)}/
    end
  end

  context 'with HTML in the name or role' do
    let(:values) { [Arclight::NameWithRole.new(name: '<script>alert(1)</script>', role: '<b>donor</b>')] }

    it 'escapes it' do
      expect(rendered).to have_no_css('dd script')
      expect(rendered).to have_no_css('dd b')
      expect(rendered).to have_css('dd .text-muted', text: '<b>donor</b>')
    end
  end

  context 'without any names' do
    let(:values) { [] }

    it 'does not render' do
      expect(rendered).to have_no_css('dt')
    end
  end
end
