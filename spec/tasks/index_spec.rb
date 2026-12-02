# frozen_string_literal: true

require 'spec_helper'
require 'rake'
require 'open-uri'
require 'stringio'

RSpec.describe 'arclight:index_url' do # rubocop:disable RSpec/DescribeClass
  let(:xml) { '<ead><eadheader><eadid>sample</eadid></eadheader></ead>' }
  let(:indexed_files) { [] }
  let(:index_task) { Rake::Task['arclight:index'] }
  let(:task) { Rake::Task['arclight:index_url'] }

  around do |example|
    original_application = Rake.application
    Rake.application = Rake::Application.new
    example.run
  ensure
    Rake.application = original_application
  end

  before do
    stub_const('ENV', ENV.to_h.except('URL', 'FILE'))
    load Arclight::Engine.root.join('lib/tasks/index.rake')
    index_task.clear
    index_task.enhance do
      indexed_files << { path: ENV.fetch('FILE'), contents: File.read(ENV.fetch('FILE')) }
    end
  end

  %w[http https].each do |scheme|
    context "with an #{scheme} URL" do
      before do
        ENV['URL'] = "#{scheme}://example.com/ead.xml"
        allow(URI).to receive(:open).with(ENV.fetch('URL')).and_yield(StringIO.new(xml))
      end

      it 'downloads the EAD and makes it available to the index task' do
        task.invoke

        expect(indexed_files.length).to eq 1
        expect(Nokogiri::XML(indexed_files.first[:contents]).at_xpath('//eadid').text).to eq 'sample'
        expect(File.exist?(indexed_files.first[:path])).to be false
      end
    end
  end

  it 'requires a URL' do
    expect { task.invoke }.to raise_error(RuntimeError, /Please specify your EAD document/)
  end

  it 'does not index when the download fails' do
    ENV['URL'] = 'https://example.com/missing.xml'
    allow(URI).to receive(:open).with(ENV.fetch('URL')).and_raise(OpenURI::HTTPError.new('404 Not Found', StringIO.new))

    expect { task.invoke }.to raise_error(OpenURI::HTTPError, '404 Not Found')
    expect(indexed_files).to be_empty
  end
end
