# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Arclight::EadFormatHelpers do
  describe '#render_html_tags' do
    it 'transforms each value with Arclight::EadToHtmlTransformer' do
      allow(Arclight::EadToHtmlTransformer).to receive(:new).and_call_original
      content = helper.render_html_tags(value: ['<emph render="bold">Hello</emph>'])
      expect(Arclight::EadToHtmlTransformer).to have_received(:new)
      expect(content).to eq '<strong>Hello</strong>'
    end

    context 'with multiple values' do
      it 'wraps multi-value fields in <p> if unwrapped' do
        content = helper.render_html_tags(value: %w[Hello world])
        expect(content).to eq_ignoring_whitespace '<p>Hello</p><p>world</p>'
      end

      it 'does not wrap in value in <p> if already wrapped' do
        content = helper.render_html_tags(value: %w[<p>Hello</p> <p>world</p>])
        expect(content).to eq_ignoring_whitespace '<p>Hello</p><p>world</p>'
      end

      it 'keeps single-value fields unwrapped' do
        content = helper.render_html_tags(value: %w[Hello])
        expect(content).to eq_ignoring_whitespace 'Hello'
      end
    end
  end
end
