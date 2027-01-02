# frozen_string_literal: true

require_relative "../arranging-for-guitar/music"

module Arranging
  # The music that the rest of the series leans on, a few lines at a time.
  module Basics
    module_function

    # segment: every_c
    def every_c
      %w[C2 C3 C4 C5].map { |name| Pitch.number(name) }
      # => [36, 48, 60, 72]
    end
    # end: every_c

    # segment: swings
    # How often a string swings back and forth in a second. A4 is 440 by agreement.
    def swings(name)
      half_steps = Pitch.number(name) - Pitch.number("A4")
      440 * 2**(half_steps / 12.0)
    end
    # end: swings

    # segment: every_a
    def every_a
      %w[A2 A3 A4].map { |name| swings(name) }
      # => [110.0, 220.0, 440.0]
    end
    # end: every_a

    # segment: up_a_string
    def up_a_string
      guitar = Guitar.new
      (0..5).map { |fret| Pitch.name(guitar.pitch(Place.new(string: 2, fret:))) }
      # => ["B3", "C4", "C#4", "D4", "D#4", "E4"]
    end
    # end: up_a_string

    # segment: first_tab
    def first_tab
      Tab.render([
        [Place.new(string: 2, fret: 1)],
        [Place.new(string: 1, fret: 0)],
        [Place.new(string: 5, fret: 3), Place.new(string: 1, fret: 3)]
      ])
    end
    # end: first_tab

    # segment: gaps
    def gaps(names)
      names.map { |name| Pitch.number(name) }.each_cons(2).map { |from, to| to - from }
    end
    # end: gaps

    # segment: same_tune
    def same_tune
      [gaps(%w[B1 C#2 D2 E2 F#2 D2 F#2]), gaps(%w[A2 B2 C3 D3 E3 C3 E3])]
      # => [[2, 1, 2, 2, -4, 4], [2, 1, 2, 2, -4, 4]]
    end
    # end: same_tune

    # segment: scales
    # How far each note of a scale is from the last.
    MAJOR = [2, 2, 1, 2, 2, 2, 1].freeze
    MINOR = [2, 1, 2, 2, 1, 2, 2].freeze

    def scale(home, steps)
      steps
        .reduce([Pitch.number(home)]) { |climbed, step| [*climbed, climbed.last + step] }
        .map { |number| Pitch.name(number) }
    end
    # end: scales

    # segment: major_scale
    def major_scale
      scale("C4", MAJOR)
      # => ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"]
    end
    # end: major_scale

    # segment: minor_scales
    def minor_scales
      [scale("C#4", MINOR), scale("D4", MINOR)]
      # => [["C#4", "D#4", "E4", "F#4", "G#4", "A4", "B4", "C#5"],
      #     ["D4", "E4", "F4", "G4", "A4", "A#4", "C5", "D5"]]
    end
    # end: minor_scales
  end
end
