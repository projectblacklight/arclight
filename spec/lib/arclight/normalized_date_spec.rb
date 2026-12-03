# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::NormalizedDate do
  subject(:normalized_date) { described_class.new(date_inclusive, date_bulk, date_other).to_s }

  let(:date_inclusive) { ['1990-2000'] }
  let(:date_bulk) { '1999-2005' }
  let(:date_other) { 'Undated' }

  context 'with inclusive, bulk, and other dates' do
    it 'joins dates' do
      expect(normalized_date).to eq '1990-2000, Undated, bulk 1999-2005'
    end

    context 'with multiple normalized dates' do
      let(:date_inclusive) { %w[1990 1992] }

      it 'are joined w/ a comma' do
        expect(normalized_date).to eq '1990, 1992, Undated, bulk 1999-2005'
      end
    end
  end

  context 'with special case dates' do
    # NOTE: This test is the only place where the code that exercises this is routable
    # This has to be a multidimensional array, and the resulting XML nodes sent in are always flat
    context 'with multiple date ranges' do
      let(:date_inclusive) { [%w[1990-2000 2001-2002 2004]] }
      let(:date_bulk) { '1990-2004' }

      it 'uses compressed joined years' do
        expect(normalized_date).to eq '1990-2002, 2004, Undated, bulk 1990-2004'
      end
    end

    context 'with an undated bulk date' do
      let(:date_bulk) { 'n.d.' }

      it 'do not normalized term "undated"' do
        expect(normalized_date).to eq '1990-2000, Undated, bulk n.d.'
      end
    end

    context 'with a circa bulk date' do
      let(:date_bulk) { 'c.1995' }

      it 'do not normalized term "circa"' do
        expect(normalized_date).to eq '1990-2000, Undated, bulk c.1995'
      end
    end

    context 'without bulk or other dates' do
      let(:date_bulk) { nil }
      let(:date_other) { nil }

      it 'uses inclusive date only' do
        expect(normalized_date).to eq '1990-2000'
      end
    end

    context 'with only an other date' do
      let(:date_inclusive) { nil }
      let(:date_bulk) { nil }
      let(:date_other) { 'n.d.' }

      it 'uses other' do
        expect(normalized_date).to eq 'n.d.'
      end
    end

    context 'without an inclusive date' do
      let(:date_inclusive) { nil }

      it 'uses other and bulk' do
        expect(normalized_date).to eq 'Undated, bulk 1999-2005'
      end
    end

    context 'without any dates' do
      let(:date_inclusive) { nil }
      let(:date_bulk) { nil }
      let(:date_other) { nil }

      it 'does not know what to do' do
        expect(normalized_date).to be_nil
      end
    end
  end
end
