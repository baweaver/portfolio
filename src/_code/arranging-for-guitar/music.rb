# frozen_string_literal: true

# What all ten parts of "Arranging for Guitar in Ruby" have in common. Part 1 introduces it.

module Arranging
  # segment: pitch
  module Pitch
    NAMES = %w[C C# D D# E F F# G G# A A# B].freeze
    OCTAVE = NAMES.size

    module_function

    # "C4" is the middle C of a piano, and MIDI calls it 60.
    def number(name)
      letter, octave = name.match(/\A([A-G]#?)(\d)\z/)&.captures
      place = NAMES.index(letter) or raise ArgumentError, "#{name} isn't a note"
      place + OCTAVE * (octave.to_i + 1)
    end

    def name(number)
      octave, letter = number.divmod(OCTAVE)
      "#{NAMES[letter]}#{octave - 1}"
    end
  end
  # end: pitch

  # A note that starts and lasts for so many beats.
  Note = Data.define(:pitch, :start, :length) do
    def stop = start + length
    def name = Pitch.name(pitch)
  end

  # segment: guitar
  Place = Data.define(:string, :fret) do
    def open? = fret.zero?
  end

  class Guitar
    # String 1 is the highest, and the one closest to the floor.
    STANDARD = { 1 => "E4", 2 => "B3", 3 => "G3", 4 => "D3", 5 => "A2", 6 => "E2" }.freeze
    DROP_D = STANDARD.merge(6 => "D2").freeze
    FRETS = 19

    attr_reader :tuning

    def initialize(tuning: STANDARD)
      @tuning = tuning.transform_values { |name| Pitch.number(name) }
    end

    def places(pitch)
      tuning
        .map { |string, open| Place.new(string:, fret: pitch - open) }
        .select { |place| place.fret.between?(0, FRETS) }
    end

    def pitch(place) = tuning.fetch(place.string) + place.fret

    def lowest = tuning.values.min
  end
  # end: guitar

  # segment: tab
  module Tab
    module_function

    # Each moment is a list of places that are played together.
    def render(moments, guitar: Guitar.new)
      guitar.tuning.map { |string, open|
        cells = moments.map { |places| cell(places, string:) }
        "#{Pitch.name(open)[0]}|-#{cells.join("-")}-|"
      }.join("\n")
    end

    def cell(places, string:)
      width = places.map { |place| place.fret.to_s.size }.max || 1
      fret = places.find { |place| place.string == string }&.fret
      fret.to_s.rjust(width, "-")
    end
  end
  # end: tab
end
