# frozen_string_literal: true

require_relative "real_guitar"
require_relative "room"

module Arranging
  # The recordings aren't here, so a string made of arithmetic stands in for them.
  RSpec.describe RealGuitar do
    def string(name, length: 3.0, start: 0.0) = Note.new(pitch: Pitch.number(name), start:, length:)

    let(:scale) do
      notes = %w[E2 F2 F#2].each_with_index.map { |name, place| string(name, start: place * 4.0) }
      Sound.samples(notes).map { |sample| sample * 10_000 }
    end
    let(:range) { Pitch.number("E2")..Pitch.number("F#2") }

    it "reads how far up a file goes" do
      expect(RealGuitar.range("Guitar.ff.sulD.C4Ab4.aif")).to eq(Pitch.number("C4")..Pitch.number("G#4"))
    end

    it "cuts a file into its notes, and hears how high each one is" do
      takes = RealGuitar.cut(scale, within: range)

      expect(takes.map(&:pitch)).to match([40, 41, 42].map { |pitch| be_within(0.03).of(pitch) })
    end

    it "brings a note to where it's wanted" do
      low = RealGuitar.cut(scale, within: range).first
      lower = RealGuitar.tuned(low.samples, by: -2, wanted: Sound::RATE * 2)
      heard = RealGuitar.heard(lower[RealGuitar::ATTACK_OVER, RealGuitar::LISTENED_TO], within: 36..40)

      expect(heard).to be_within(0.05).of(38)
    end

    it "takes the string that the tab asks for, at the fret that it asks for" do
      takes = [40.1, 45.2, 48.0].map { |pitch| RealGuitar::Take.new(samples: [], pitch:) }
      expect(RealGuitar).to receive(:takes).with(6, "ff").and_return(takes)

      expect(RealGuitar.take(Place.new(string: 6, fret: 5), touch: RealGuitar::LOUD).pitch).to eq(45.2)
    end

    it "ends a note without a click" do
      ended = RealGuitar.stopped([1.0] * 1000, after: 800)

      expect(ended.each_cons(2).map { |one, other| (one - other).abs }.max).to be < 0.02
      expect(ended.last).to be < 0.01
    end

    it "has a room that dies away" do
      clap = Room.clap
      tenth = clap.size / 10

      expect(RealGuitar.strength(clap.last(tenth))).to be < RealGuitar.strength(clap[tenth, tenth]) / 50
    end
  end
end
