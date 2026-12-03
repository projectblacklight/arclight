# frozen_string_literal: true

require 'active_support'
require 'active_support/deprecation'

# :nodoc:
module Arclight
  def self.deprecation
    @deprecation ||= ActiveSupport::Deprecation.new('3.0', 'Arclight')
  end
end
