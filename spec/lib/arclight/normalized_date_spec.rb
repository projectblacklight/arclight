# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::NormalizedDate do
  subject(:normalized_date) { described_class.new(Nokogiri::XML("<did>#{unitdates}</did>").xpath('/did/unitdate')).to_s }

  context 'with inclusive, bulk, and untyped dates' do
    let(:unitdates) do
      '<unitdate type="inclusive">1990-2000</unitdate><unitdate>Undated</unitdate><unitdate type="bulk">1999-2005</unitdate>'
    end

    it 'joins dates w/ a comma and labels bulk dates' do
      expect(normalized_date).to eq '1990-2000, Undated, bulk 1999-2005'
    end
  end

  context 'with dates out of type order' do
    let(:unitdates) do
      '<unitdate>2021</unitdate><unitdate type="bulk">2002</unitdate><unitdate type="inclusive">2002-2003</unitdate>'
    end

    it 'keeps the document order' do
      expect(normalized_date).to eq '2021, bulk 2002, 2002-2003'
    end
  end

  context 'with whitespace around a date' do
    let(:unitdates) { "<unitdate type=\"bulk\">\n  circa 1995\n</unitdate>" }

    it 'displays the date as entered, without surrounding whitespace' do
      expect(normalized_date).to eq 'bulk circa 1995'
    end
  end

  context 'with an empty date' do
    let(:unitdates) { '<unitdate type="inclusive">1990-2000</unitdate><unitdate type="bulk"> </unitdate>' }

    it 'skips it' do
      expect(normalized_date).to eq '1990-2000'
    end
  end

  context 'without any dates' do
    let(:unitdates) { '' }

    it 'is nil' do
      expect(normalized_date).to be_nil
    end
  end
end
