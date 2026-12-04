# frozen_string_literal: true

require 'zeitwerk'
require 'arclight/deprecation'

# Sets up autoloading of the Arclight namespace from lib/arclight. This is separate
# from lib/arclight.rb so the traject configs can load Arclight's classes without
# loading the engine (and thereby Rails and Blacklight).
module Arclight
  LOADER = Zeitwerk::Loader.new.tap do |loader|
    loader.tag = 'arclight'
    loader.inflector.inflect('version' => 'VERSION')
    loader.push_dir(__dir__, namespace: Arclight)
    loader.ignore(
      __FILE__,
      "#{__dir__}/deprecation.rb",
      "#{__dir__}/traject/ead2_config.rb",
      "#{__dir__}/traject/ead2_component_config.rb"
    )
    loader.setup
  end
end
