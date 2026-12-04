# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::UpperMetadataLayoutComponent, type: :component do
  let(:field) do
    instance_double(Blacklight::FieldPresenter, key: 'extent', label: 'Extent', render: ['15 linear feet', '3 CDs'],
                                                render_field?: true, layout_component: nil)
  end

  before do
    render_inline(Blacklight::MetadataFieldComponent.new(field: field, layout: described_class, show: true))
  end

  it 'offsets the label' do
    expect(page).to have_css('dt.offset-md-1.col-md-3', text: 'Extent')
  end

  it 'lines up additional values under the first value' do
    expect(page).to have_css('dd.offset-md-4.col-md-8', text: '3 CDs')
  end
end
