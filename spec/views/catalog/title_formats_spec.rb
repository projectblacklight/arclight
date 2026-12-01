# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'catalog/show' do
  let(:document) do
    SolrDocument.new(id: 'formatted-title', level_ssm: ['File'], normalized_title_ssm: ['My Title, 2000'],
                     normalized_title_html_ssm: ['<unittitle>My <title render="italic">Title</title></unittitle>, 2000'])
  end
  let(:config) { Blacklight::Configuration.new }
  let(:presenter) { Arclight::ShowPresenter.new(document, view, config) }

  it 'uses the plain title field in text email' do
    config.add_email_field 'title', field: 'normalized_title_ssm'
    assign(:documents, [document])
    assign(:url_gen_params, { host: 'example.org' })
    allow(view).to receive_messages(document_presenter: presenter, blacklight_config: config, action_name: 'email_record')
    render template: 'record_mailer/email_record', formats: [:text]
    expect(rendered).to include 'My Title, 2000'
    expect(rendered).not_to include '<em>', '<title', '&lt;'
  end

  it 'exports the title as plain text in JSON' do
    assign(:document, document)
    allow(view).to receive_messages(document_presenter: presenter, action_name: 'show')
    render template: 'catalog/show', formats: [:json]
    expect(JSON.parse(rendered).dig('data', 'attributes', 'title')).to eq 'My Title, 2000'
  end
end
