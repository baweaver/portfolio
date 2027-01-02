# frozen_string_literal: true

# Plays a tab that Mertz wrote, and puts the recording into the site's folder:
#   mertz elegie.mxl --measures 3-6 -o elegie.json
#   IOWA_GUITAR=folder ruby src/_code/arranging-for-guitar/play_tab.rb elegie.json elegie-by-mertz
require "json"
require_relative "recordings"

tab, name = ARGV
samples = Arranging::RealGuitar.of_tab(JSON.parse(File.read(tab)))
Arranging::Room.write(samples, file: Arranging::Recordings.file(name), share: Arranging::Room::FOR_A_TUNE)
