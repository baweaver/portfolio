# frozen_string_literal: true

require_relative "../arranging-for-guitar/music"

module Arranging
  module Bells
    # segment: written
    # The lowest note of each bell as Rachmaninoff wrote it, far down on the piano.
    BELLS = %w[A1 G#1 C#1].map { |name| Pitch.number(name) }.freeze
    # end: written

    # segment: homes
    TUNINGS = { "standard" => Guitar::STANDARD, "drop D" => Guitar::DROP_D }.freeze
    # In half steps, as far as half an octave down or up.
    SHIFTS = (-6..5).to_a.freeze
    # end: homes

    module_function

    # segment: raise_each
    def raise_each(pitches, guitar:)
      pitches.map do |pitch|
        pitch += Pitch::OCTAVE while pitch < guitar.lowest
        pitch
      end
    end
    # end: raise_each

    # segment: raise_each_result
    def raise_each_result
      raise_each(BELLS, guitar: Guitar.new).map { |pitch| Pitch.name(pitch) }
      # => ["A2", "G#2", "C#3"]
    end
    # end: raise_each_result

    # segment: falls
    def falls?(pitches)
      pitches.each_cons(2).all? { |one, following| following < one }
    end
    # end: falls

    # segment: falls_result
    def falls_result
      [falls?(BELLS), falls?(raise_each(BELLS, guitar: Guitar.new))]
      # => [true, false]
    end
    # end: falls_result

    # segment: raise_all
    def raise_all(pitches, guitar:)
      while pitches.any? { |pitch| pitch < guitar.lowest }
        pitches = pitches.map { |pitch| pitch + Pitch::OCTAVE }
      end
      pitches
    end
    # end: raise_all

    # segment: raise_all_result
    def raise_all_result
      raise_all(BELLS, guitar: Guitar.new).map { |pitch| Pitch.name(pitch) }
      # => ["A3", "G#3", "C#3"]
    end
    # end: raise_all_result

    # segment: homes
    Home = Data.define(:shift, :tuning, :bells) do
      def guitar = Guitar.new(tuning: TUNINGS.fetch(tuning))
      def open = bells.count { |pitch| guitar.places(pitch).any?(&:open?) }
      def names = bells.map { |pitch| Pitch.name(pitch) }.join(" ")
      def to_s = format("%+d in %-8s  %-11s  %d open", shift, tuning, names, open)
    end

    def homes
      SHIFTS.product(TUNINGS.keys).map do |shift, tuning|
        guitar = Guitar.new(tuning: TUNINGS.fetch(tuning))
        moved = BELLS.map { |pitch| pitch + shift }
        Home.new(shift:, tuning:, bells: raise_each(moved, guitar:))
      end
    end
    # end: homes

    # segment: falling_homes
    def falling_homes
      homes
        .select { |home| falls?(home.bells) }
        .sort_by { |home| [-home.open, home.shift.abs] }
    end
    # end: falling_homes

    def falling_homes_result
      falling_homes.map(&:to_s).join("\n")
    end
  end
end
