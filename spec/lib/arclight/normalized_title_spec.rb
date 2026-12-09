# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::NormalizedTitle do
  subject(:normalized_title) { described_class.new(title, date).to_s }

  let(:title) { 'My Title' }
  let(:date) { '1990-2000' }
  let(:id) { '1234' }

  context 'with a title and date' do
    it 'joins the title and date' do
      expect(normalized_title).to eq 'My Title, 1990-2000'
    end
  end

  context 'with special case titles' do
    context 'with a punctuated title' do
      let(:title) { 'My, Title' }

      it 'joins the title as-is and date' do
        expect(normalized_title).to eq 'My, Title, 1990-2000'
      end
    end

    context 'with a trailing comma' do
      let(:title) { 'My Title,' }

      it 'cleans up the title and joins with the date' do
        expect(normalized_title).to eq 'My Title, 1990-2000'
      end
    end

    context 'with a trailing comma inside quotes' do
      let(:title) { '"My Title,"' }

      it 'is buggy but we allow it' do
        expect(normalized_title).to eq '"My Title,", 1990-2000'
      end
    end

    context 'with surrounding whitespace' do
      let(:title) { '   My Title   ' }

      it 'cleans up the title and joins with the date' do
        expect(normalized_title).to eq 'My Title, 1990-2000'
      end
    end

    context 'with title text separated by commas and spaces' do
      let(:title) { 'Geometries: The Song and Dance in Example Magazine , Bolded Media Files , American University' }

      it 'removes spaces before commas' do
        expect(normalized_title).to eq 'Geometries: The Song and Dance in Example Magazine, Bolded Media Files, American University, 1990-2000'
      end
    end

    context 'with a blank title' do
      let(:title) { '  ' }

      it 'uses only the date' do
        expect(normalized_title).to eq date
      end
    end

    context 'without a title' do
      let(:title) { nil }

      it 'uses only the date' do
        expect(normalized_title).to eq date
      end
    end
  end

  context 'with literal angle brackets and ampersands' do
    let(:title) { '2 < 3 & 4 > 1,' }

    it 'preserves plain text characters' do
      expect(normalized_title).to eq '2 < 3 & 4 > 1, 1990-2000'
    end
  end

  context 'with XML formatting' do
    let(:title) { '<unittitle>Ambassadorship--<emph render="italic">Correspondence,</emph> </unittitle>' }
    let(:date) { '1999-2013' }

    it 'removes the trailing comma inside formatting without removing the tags' do
      expect(normalized_title).to eq '<unittitle>Ambassadorship--<emph render="italic">Correspondence</emph> </unittitle>, 1999-2013'
    end

    context 'with punctuation outside the formatting' do
      let(:title) { '<unittitle><title render="italic">My Title, Certainly</title>,</unittitle>' }

      it 'removes only the final comma' do
        expect(normalized_title).to eq '<unittitle><title render="italic">My Title, Certainly</title></unittitle>, 1999-2013'
      end
    end
  end

  context 'with special case dates' do
    context 'with surrounding whitespace' do
      let(:date) { '  1990-2000  ' }

      it 'joins the title and date' do
        expect(normalized_title).to eq 'My Title, 1990-2000'
      end
    end

    context 'with just n.d.' do
      let(:date) { 'n.d.' }

      it 'joins the title and date as-is' do
        expect(normalized_title).to eq 'My Title, n.d.'
      end
    end

    context 'with an extra n.d.' do
      let(:date) { '1990-2000, bulk n.d.' }

      it 'joins the title and date as-is' do
        expect(normalized_title).to eq 'My Title, 1990-2000, bulk n.d.'
      end
    end

    context 'with an extra year/range' do
      let(:date) { '1956-1994, bulk 1968-1993' }

      it 'joins the title and date as-is' do
        expect(normalized_title).to eq 'My Title, 1956-1994, bulk 1968-1993'
      end
    end

    context 'with a blank date' do
      let(:date) { '   ' }

      it 'uses only the title' do
        expect(normalized_title).to eq title
      end
    end

    context 'without a date' do
      let(:date) { nil }

      it 'uses only the title' do
        expect(normalized_title).to eq title
      end
    end
  end

  context 'without a title or date' do
    let(:title) { nil }
    let(:date) { nil }

    it do
      expect { normalized_title }.to raise_error(
        Arclight::Exceptions::TitleNotFound,
        '<unittitle/> or <unitdate/> must be present for all documents and components'
      )
    end
  end
end
