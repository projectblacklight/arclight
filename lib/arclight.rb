# frozen_string_literal: true

require 'arclight/version'
require 'arclight/engine'

# :nodoc:
module Arclight
  autoload :Routes, 'arclight/routes'

  def self.deprecation
    @deprecation ||= ActiveSupport::Deprecation.new('3.0', 'Arclight')
  end
end

require 'arclight/repository'
require 'arclight/year_range'
