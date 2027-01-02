# frozen_string_literal: true

require_relative "real_guitar"
require_relative "room"

module Arranging
  # The recordings aren't here, so a string made of arithmetic stands in for them.
  RSpec.describe RealGuitar do
    before { RealGuitar.instance_variable_set(:@cleanest, nil) }

    def string(name, length: 3.0, start: 0.0) = Note.new(pitch: Pitch.number(name), start:, length:)

    let(:scale) do
      notes = %w[E2 F2 F#2].each_with_index.map { |name, place| string(name, start: place * 4.0) }
      Sound.samples(notes).map { |sample| sample * 10_000 }
    end
    let(:fading) { Array.new(Sound::RATE * 2) { |at| 1000.0 * 0.5**(at.fdiv(Sound::RATE)) } }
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
      takes = [40.1, 45.2, 48.0].map { |pitch| RealGuitar::Take.new(samples: fading, pitch:) }
      expect(RealGuitar).to receive(:takes).with(6, "ff").and_return(takes)

      expect(RealGuitar.take(Place.new(string: 6, fret: 5), touch: RealGuitar::LOUD).pitch).to eq(45.2)
    end

    it "plays a note on the longest string, and past the end of the neck where a piano goes lower" do
      places = %w[E4 D4 C1].map { |name| RealGuitar.place_for(Pitch.number(name)) }

      expect(places.map { |place| [place.string, place.fret] }).to eq([[1, 0], [2, 3], [6, -16]])
    end

    it "plays a note on the string where it's the loudest next to the hiss" do
      random = Random.new(1)
      allow(RealGuitar).to receive(:take) do |place, **|
        hiss = place.string == 4 ? 1 : 10
        RealGuitar::Take.new(samples: fading.each_with_index.map { |loud, at| loud * Math.sin(at / 50.0) + random.rand(-hiss..hiss) }, pitch: 57)
      end

      expect(RealGuitar.cleanest(Pitch.number("A3")).first).to eq(Place.new(string: 4, fret: 7))
    end

    it "plays the tab that Mertz wrote, with the tune above the rest" do
      note = { "string" => 5, "fret" => 3, "stop" => 96, "tune" => true }
      tab = { "tuning" => [38, 45, 50, 55, 59, 64], "beat" => 48, "tempos" => [[0, 72.0]], "steps" => [{ "at" => 48, "notes" => [note, { "string" => 0, "fret" => 0, "stop" => 144 }] }] }
      allow(RealGuitar).to receive(:cleaner_touch).and_return(RealGuitar::MEDIUM)
      expect(RealGuitar).to receive(:samples) do |struck, guitar:, tempo:, loudness:|
        expect(struck.map { |one| [one.place.string, one.place.fret, one.start, one.length] }).to eq([[1, 3, 1.0, 1.0], [6, 0, 1.0, 2.0]])
        expect([guitar.lowest, tempo, *loudness.values]).to eq([38, 72.0, 1.0, RealGuitar::UNDER_A_TUNE])
      end

      RealGuitar.of_tab(tab)
    end

    it "takes the next fret where a recording gets louder again after it was struck" do
      swells = fading.each_with_index.map { |sample, at| at > Sound::RATE / 2 ? sample * 4 : sample }
      takes = [[45.0, swells], [46.0, fading]].map { |pitch, samples| RealGuitar::Take.new(samples:, pitch:) }
      expect(RealGuitar).to receive(:takes).and_return(takes)

      expect(RealGuitar.take(Place.new(string: 6, fret: 5), touch: RealGuitar::LOUD).pitch).to eq(46.0)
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
