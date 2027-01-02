# frozen_string_literal: true

require_relative "music"

module Arranging
  RSpec.describe "Arranging for Guitar: what all parts share" do
    describe Pitch do
      it "says so when a name isn't a note" do
        %w[H4 E#4 C loud].each do |name|
          expect { Pitch.number(name) }.to raise_error(ArgumentError, "#{name} isn't a note")
        end
      end

      it "numbers pitches the way MIDI does" do
        expect(Pitch.number("C4")).to eq(60)
        expect(Pitch.number("E2")).to eq(40)
        expect(Pitch.number("C#1")).to eq(25)
      end

      it "gives back every name that it read" do
        (21..108).each { |number| expect(Pitch.number(Pitch.name(number))).to eq(number) }
      end
    end

    describe Note do
      it "knows its name and when it's over" do
        note = Note.new(pitch: 60, start: 1.5, length: 0.5)

        expect(note.name).to eq("C4")
        expect(note.stop).to eq(2.0)
      end
    end

    describe Guitar do
      it "never gives a place that sounds like another note" do
        [Guitar::STANDARD, Guitar::DROP_D].each do |tuning|
          guitar = Guitar.new(tuning:)

          (38..83).each do |pitch|
            expect(guitar.places(pitch).map { |place| guitar.pitch(place) }.uniq).to eq([pitch]).or eq([])
          end
        end
      end

      it "has no place for notes outside of its range" do
        expect(Guitar.new.places(Pitch.number("D2"))).to be_empty
        expect(Guitar.new.places(Pitch.number("C6"))).to be_empty
      end

      it "reaches a D when the lowest string is tuned down" do
        expect(Pitch.name(Guitar.new.lowest)).to eq("E2")
        expect(Pitch.name(Guitar.new(tuning: Guitar::DROP_D).lowest)).to eq("D2")
      end
    end

    describe Tab do
      it "writes a line for each string, with frets of two digits lined up" do
        moments = [
          [Place.new(string: 6, fret: 0), Place.new(string: 1, fret: 12)],
          [Place.new(string: 2, fret: 3)],
          []
        ]

        expect(Tab.render(moments)).to eq(<<~TAB.chomp)
          E|-12-----|
          B|----3---|
          G|--------|
          D|--------|
          A|--------|
          E|--0-----|
        TAB
      end
    end
  end
end
