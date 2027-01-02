# frozen_string_literal: true

require_relative "../arranging-for-guitar/recordings"
require_relative "fingering"

module Arranging
  # The recordings of this post, made out of its own notes. Write them with
  #   ruby src/_code/arranging-for-guitar/write_recordings.rb mountain_king_in_a_minor three_as major_scale minor_scales
  module Recordings
    module_function

    # How long each note of the Mountain King lasts, in halves of a beat.
    GRIEGS_LENGTHS = [*[1] * 6, 2, 1, 1, 2, 1, 1, 2, *[1] * 12, 4].freeze

    def mountain_king_in_a_minor
      starts = GRIEGS_LENGTHS.reduce([0]) { |marks, length| [*marks, marks.last + length] }
      tune = Fingering::MOUNTAIN_KING.zip(starts, GRIEGS_LENGTHS).map do |name, start, length|
        Note.new(pitch: Pitch.number(name), start: start / 2.0, length: length / 2.0)
      end
      RealGuitar.of_notes(tune, tempo: 112)
    end

    def three_as = RealGuitar.of_notes(line("A2 - A3 - A4 - A2+A3+A4 - - -"), tempo: 80)

    def major_scale = Sound.samples(line("C4 D4 E4 F4 G4 A4 B4 - . . C5 - -"), tempo: 100)

    def minor_scales
      scales = ["C#4 D#4 E4 F#4 G#4 A4 B4 C#5 -", "D4 E4 F4 G4 A4 A#4 C5 D5 -"]
      Sound.samples(in_turn(*scales.map { |scale| line(scale) }), tempo: 100)
    end

    ALL.concat(%i[mountain_king_in_a_minor three_as major_scale minor_scales])
    REAL.concat(%i[mountain_king_in_a_minor three_as])
  end
end
