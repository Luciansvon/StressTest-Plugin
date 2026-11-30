# frozen_string_literal: true

require 'sketchup.rb'
require 'extensions.rb'

module Luciansvon
  module StressTest
    unless file_loaded?(__FILE__)
      extension = SketchupExtension.new('StressTest Plugin', 'luciansvon_stress_test/main')
      extension.description = 'Fondasi untuk analisis tegangan pada model SketchUp.'
      extension.version = '0.3.1'
      extension.creator = 'Luciansvon'

      Sketchup.register_extension(extension, true)
      file_loaded(__FILE__)
    end
  end
end
