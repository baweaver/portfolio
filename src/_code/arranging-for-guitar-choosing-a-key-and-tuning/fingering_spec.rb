# frozen_string_literal: true

require_relative "basics"
require_relative "fingering"
require_relative "bells"
require_relative "grips"
require_relative "../arranging-for-guitar/shown"

module Arranging
  RSpec.describe "Arranging for Guitar: Choosing a Key and Tuning" do
    modules = [Basics, Fingering, Bells, Grips]
    %w[basics fingering bells grips].each do |file|
      it_behaves_like "code that shows what it returns", File.join(__dir__, "#{file}.rb"), modules
    end
    it_behaves_like "output that came from the code", File.join(__dir__, "output.txt"), modules

    describe Basics do
      it "gets twice as fast with every octave, and never slower on the way up" do
        speeds = (40..83).map { |number| Basics.swings(Pitch.name(number)) }

        expect(speeds).to eq(speeds.sort)
        expect(speeds.last(32).zip(speeds).map { |high, low| (high / low).round(6) }.uniq).to eq([2.0])
      end

      it "starts the Mountain King with the first steps of a minor scale" do
        grieg, ours = Basics.same_tune

        expect([grieg, ours].map { |tune| tune.first(4) }).to eq([Basics::MINOR.first(4)] * 2)
      end

      it "climbs a whole octave with either scale" do
        expect([Basics::MAJOR, Basics::MINOR].map(&:sum)).to eq([Pitch::OCTAVE] * 2)
      end
    end

    describe Fingering do
      let(:guitar) { Guitar.new }

      it "plays the right notes with every way of choosing" do
        [Fingering::MOUNTAIN_KING.first(5), Fingering::AGITATO].each do |names|
          [Fingering.lowest_fret(names), Fingering.least_travel(names)].each do |places|
            expect(places.map { |place| Pitch.name(guitar.pitch(place)) }).to eq(names)
          end
        end
      end

      it "scores what a hand plays by hand, and it's the same tune" do
        expect(Fingering.by_hand.map { |place| Pitch.name(guitar.pitch(place)) }).to eq(Fingering::MOUNTAIN_KING)
      end

      it "is Grieg's tune, every note moved up by the same ten half steps" do
        written = %w[
          B1 C#2 D2 E2 F#2 D2 F#2 F2 C#2 F2 E2 C2 E2
          B1 C#2 D2 E2 F#2 D2 F#2 B2 A2 F#2 D2 F#2 A2
        ].map { |name| Pitch.number(name) }
        ours = Fingering::MOUNTAIN_KING.map { |name| Pitch.number(name) }

        expect(ours.zip(written).map { |high, low| high - low }.uniq).to eq([10])
      end

      it "stays within the first three frets" do
        expect(Fingering.lowest_fret(Fingering::MOUNTAIN_KING).map(&:fret).max).to eq(3)
      end

      it "keeps Rachmaninoff's four notes between two frets, on three strings" do
        places = Fingering.least_travel(Fingering::AGITATO)

        expect(places.map(&:fret)).to eq([11, 10, 10, 10])
        expect(places.map(&:string)).to eq([3, 2, 1, 3])
      end

      it "counts only the places that agree" do
        same, other = Place.new(string: 1, fret: 3), Place.new(string: 2, fret: 8)

        expect(Fingering.agreement([same, other], [same, same])).to eq(50.0)
      end

      it "doesn't charge for open strings" do
        places = [Place.new(string: 1, fret: 5), Place.new(string: 1, fret: 0), Place.new(string: 2, fret: 6)]

        expect(Fingering.travel(places)).to eq(1)
      end

      it "has nothing to do for no notes, and doesn't move for one" do
        expect([Fingering.lowest_fret([]), Fingering.least_travel([])]).to eq([[], []])
        expect(Fingering.ways([])).to eq(1)
        expect(Fingering.travel(Fingering.least_travel(["A3"]))).to eq(0)
      end

      it "names the note that the guitar doesn't have" do
        %w[C6 D2].each do |name|
          expect { Fingering.lowest_fret(["E4", name]) }.to raise_error(ArgumentError, /no #{name}/)
          expect { Fingering.least_travel(["E4", name]) }.to raise_error(ArgumentError, /no #{name}/)
          expect(Fingering.ways(["E4", name])).to eq(0)
        end
      end
    end

    describe Bells do
      it "leaves notes alone that the guitar can play" do
        expect(Bells.raise_each([Pitch.number("E2")], guitar: Guitar.new)).to eq([Pitch.number("E2")])
      end

      it "keeps the distances between notes when all of them are raised" do
        raised = Bells.raise_all(Bells::BELLS, guitar: Guitar.new)

        expect(raised.zip(Bells::BELLS).map { |high, low| high - low }.uniq).to eq([24])
      end

      it "doesn't take a repeated note for a fall" do
        expect(Bells.falls?([40, 40])).to be(false)
      end

      it "has nothing to raise when there are no bells, and one bell can't fail to fall" do
        guitar = Guitar.new

        expect([Bells.raise_each([], guitar:), Bells.raise_all([], guitar:)]).to eq([[], []])
        expect(Bells.falls?([])).to be(true)
        expect(Bells.falls?(Bells.raise_all([25], guitar:))).to be(true)
      end

      it "finds D minor in drop D first, and no other home with two open strings" do
        first, *others = Bells.falling_homes

        expect(first).to have_attributes(shift: 1, tuning: "drop D", open: 2)
        expect(others.map(&:open).max).to eq(1)
      end
    end

    describe Grips do
      let(:guitar) { Guitar.new(tuning: Guitar::DROP_D) }

      it "reads a struck note, and two ways to release one" do
        expect(Grips.read_message([0x90, 33, 118])).to eq(strike: "A1", loudness: 118)
        expect(Grips.read_message([0x90, 33, 0])).to eq(release: "A1")
        expect(Grips.read_message([0x80, 33, 64])).to eq(release: "A1")
      end

      it "never asks for two notes on one string or for more than four frets" do
        %w[A#2 A2 D2].each do |name|
          grips = Grips.grips(Grips.octaves(Pitch.number(name)), guitar:)

          expect(grips).not_to be_empty
          grips.each do |places|
            frets = places.map(&:fret).reject(&:zero?)
            expect(places.map(&:string).uniq.size).to eq(3)
            expect(frets.max - frets.min).to be < 4
          end
        end
      end

      it "holds nothing without a finger, and one note where it's lowest" do
        expect(Grips.easiest([], guitar:)).to eq([])
        expect(Grips.easiest([Pitch.number("A2")], guitar:)).to eq([Place.new(string: 5, fret: 0)])
      end

      it "says so when no hand can hold it" do
        [%w[C6], %w[D2 E2], %w[D#2 F#5]].each do |names|
          pitches = names.map { |name| Pitch.number(name) }

          expect { Grips.easiest(pitches, guitar:) }.to raise_error(ArgumentError, /#{names.join(" ")}/)
        end
      end

      it "holds a chord of open strings without a hand" do
        expect(Grips.under_one_hand?([Place.new(string: 1, fret: 0)])).to be(true)
      end
    end
  end
end
