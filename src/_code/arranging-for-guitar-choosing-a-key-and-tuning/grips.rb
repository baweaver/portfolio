# frozen_string_literal: true

require_relative "../arranging-for-guitar/music"

module Arranging
  module Grips
    # segment: grips
    # In frets.
    HAND = 4
    # end: grips

    module_function

    # segment: read_message
    def read_message(bytes)
      case bytes
      in [0x90..0x9F, pitch, 1.. => loudness]
        { strike: Pitch.name(pitch), loudness: }
      in [0x80..0x9F, pitch, _]
        { release: Pitch.name(pitch) }
      end
    end
    # end: read_message

    # segment: bell_and_chord
    def bell_and_chord
      [[0x90, 57, 101], [0x90, 61, 53]].map { |bytes| read_message(bytes) }
      # => [{ strike: "A3", loudness: 101 }, { strike: "C#4", loudness: 53 }]
    end
    # end: bell_and_chord

    # segment: octaves
    # The same note as deep as the guitar has it, and in the two octaves over that.
    def octaves(pitch) = Array.new(3) { |octave| pitch + Pitch::OCTAVE * octave }
    # end: octaves

    # segment: grips
    def grips(pitches, guitar:)
      return [[]] if pitches.empty?

      first, *rest = pitches.map { |pitch| guitar.places(pitch) }
      first
        .product(*rest)
        .select { |places| one_string_each?(places) && under_one_hand?(places) }
    end

    def one_string_each?(places) = places.map(&:string).uniq.size == places.size

    def under_one_hand?(places)
      lowest, highest = places.reject(&:open?).map(&:fret).minmax
      lowest.nil? || highest - lowest < HAND
    end
    # end: grips

    # segment: easiest
    def easiest(pitches, guitar:)
      found = grips(pitches, guitar:)
      names = pitches.map { |pitch| Pitch.name(pitch) }.join(" ")
      raise ArgumentError, "One hand can't hold #{names}" if found.empty?

      found.min_by { |places| [places.reject(&:open?).size, places.sum(&:fret)] }
    end
    # end: easiest

    # segment: three_big_bells
    def three_big_bells
      guitar = Guitar.new(tuning: Guitar::DROP_D)
      bells = %w[A#2 A2 D2].map { |name| octaves(Pitch.number(name)) }

      Tab.render(bells.map { |pitches| easiest(pitches, guitar:) }, guitar:)
    end
    # end: three_big_bells

    # segment: off_the_end
    def off_the_end
      %w[B5 C6].map { |name| Guitar.new.places(Pitch.number(name)).size }
      # => [1, 0]
    end
    # end: off_the_end
  end
end
