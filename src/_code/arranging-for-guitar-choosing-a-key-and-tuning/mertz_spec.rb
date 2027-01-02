# frozen_string_literal: true

require_relative "bells"
require_relative "grips"
require_relative "../arranging-for-guitar/shown"
require_relative "../arranging-for-guitar/ran"

module Arranging
  RSpec.describe "What Mertz makes of the prelude" do
    it_behaves_like "what Mertz printed", File.join(__dir__, "mertz.txt")

    let(:printed) { Ran.printed(File.join(__dir__, "mertz.txt")) }
    let(:playable) { printed.fetch(:the_whole_prelude) }
    let(:full) { printed.fetch(:everything_that_fits) }

    def notes_kept(tab) = tab[/Kept from the original: (\d+)/, 1].to_i

    def fingers(grip, guitar:) = Grips.easiest(grip, guitar:).reject(&:open?).size

    # The top of a run of moments, where Rachmaninoff wrote it. His file has these chords an octave up as well.
    def tops(tab, moments) = Ran.moments(tab)[moments].map { |struck| Pitch.name(struck.max - Ran.moved(tab)) }

    def strings_of(home) = home.guitar.tuning.values.map { |string| Pitch.name(string).delete("0-9") }

    it "chose the home that our search put second, and with everything in it the first" do
      first, second = Bells.falling_homes

      expect([Ran.moved(playable), Ran.tuning(playable)]).to eq([second.shift, strings_of(second)])
      expect([Ran.moved(full), Ran.tuning(full)]).to eq([first.shift, strings_of(first)])
    end

    it "opens with the bells that fall in E minor, each in two octaves" do
      bells = Bells.falling_homes[1].bells

      expect(Ran.moments(playable).first(3)).to eq(bells.map { |bell| Grips.octaves(bell).first(2) })
      expect(bells.map { |bell| Pitch.name(bell) }).to eq(%w[C3 B2 E2])
      expect(bells.last).to eq(Guitar.new.lowest)
    end

    it "opens with the bells that fall in D minor, each in three octaves" do
      expect(Ran.moments(full).first(3)).to eq(Bells.falling_homes.first.bells.map { |bell| Grips.octaves(bell) })
    end

    it "needs one finger for the last bell either way" do
      standard, drop_d = Guitar.new, Guitar.new(tuning: Guitar::DROP_D)

      expect(fingers(Ran.moments(playable)[2], guitar: standard)).to eq(1)
      expect(fingers(Ran.moments(full)[2], guitar: drop_d)).to eq(1)
    end

    it "has about half as many notes in what hands can play" do
      expect(notes_kept(playable).fdiv(notes_kept(full))).to be_between(0.5, 0.55)
    end

    it "answers the bells with five chords in the full version" do
      answer = tops(full, 3..9).values_at(0, 1, 2, 4, 6)

      expect(answer).to eq(%w[C#4 E4 D#4 D4 C4])
    end

    it "answers them with the same five in the other, both times" do
      five = %w[C#4 E4 D#4 D4 C4]

      expect(tops(playable, 3..9).values_at(0, 1, 2, 4, 6)).to eq(five)
      expect(tops(playable, 10..17).values_at(1, 2, 3, 5, 7)).to eq(five)
    end
  end
end
