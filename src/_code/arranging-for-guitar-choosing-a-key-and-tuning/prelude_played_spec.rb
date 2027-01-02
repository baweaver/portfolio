# frozen_string_literal: true

require_relative "prelude_played"
require_relative "../arranging-for-guitar/shown"
require_relative "../arranging-for-guitar/ran"

module Arranging
  RSpec.describe PreludePlayed do
    def chords(name)
      guitar = PreludePlayed.guitar(name)
      PreludePlayed.public_send(name).group_by(&:start).sort.map do |_, chord|
        chord.map { |one| guitar.pitch(one.place) }.sort
      end
    end

    def names(name) = chords(name).map { |chord| chord.map { |pitch| Pitch.name(pitch) } }

    it "opens with what Mertz writes when everything that fits is in it" do
      full = Ran.printed(File.join(__dir__, "mertz.txt")).fetch(:everything_that_fits)
      opening = chords(:opening)

      expect(opening).to eq(Ran.moments(full).first(opening.size))
    end

    it "strikes the bells hard and the answers softly" do
      loud, soft = PreludePlayed.opening.partition { |one| one.touch == RealGuitar::LOUD }

      expect(loud.map(&:start).uniq).to eq([0.0, 1.0, 2.0])
      expect(soft.map(&:start).min).to be > 6
    end

    it "plays the bells of step one and of step two" do
      expect(names(:bells_in_c_sharp_minor)).to eq([%w[A2], %w[G#2], %w[C#3]])
      expect(names(:bells_in_d_minor)).to eq([%w[A#2], %w[A2], %w[D2]])
    end

    it "plays the bells with one note each, and then in the octaves of the post" do
      expect(names(:louder_bells))
        .to eq([%w[A#2], %w[A2], %w[D2], %w[A#2 A#3 A#4], %w[A2 A3 A4], %w[D2 D3 D4]])
    end
  end
end
