# frozen_string_literal: true

require_relative "sound"

module Arranging
  RSpec.describe Sound do
    def note(name, start: 0, length: 0.5) = Note.new(pitch: Pitch.number(name), start:, length:)

    # How often a second the sound comes back to where it was, from the distance at which it's most like itself.
    def heard(samples, near:)
      heard = samples[4_410, 4_410]
      trip = Sound::RATE / near
      distances = ((trip * 0.94).floor..(trip * 1.06).ceil)
      best = distances.max_by { |by| (0...(heard.size - by)).sum { |at| heard[at] * heard[at + by] } }
      Sound::RATE.fdiv(best)
    end

    it "is in tune, from the lowest string to the highest" do
      %w[D2 A2 D3 G3 B3 E4].each do |name|
        swings = Sound.swings(Pitch.number(name))

        expect(heard(Sound.samples([note(name)]), near: swings)).to be_within(swings * 0.01).of(swings)
      end
    end

    it "dies away, and is quiet after the note is over" do
      samples = Sound.samples([note("A3", length: 1)])
      loudest = ->(from) { samples[(from * Sound::RATE).round, 2_000].map(&:abs).max }

      expect(loudest.(0.9)).to be < loudest.(0.1)
      expect(loudest.(1.1)).to eq(0.0)
    end

    it "keeps time in beats" do
      slow, fast = [60, 120].map { |tempo| Sound.samples([note("A3", start: 1, length: 1)], tempo:).size }

      expect(slow - fast).to be_within(1).of(Sound::RATE)
    end

    it "plays some notes softer than others" do
      soft = Sound.samples([note("A3"), note("A3", start: 1)], loudness: ->(one) { one.start.zero? ? 1.0 : 0.25 })
      first, second = [0, Sound::RATE].map { |from| soft[from, 10_000].map(&:abs).max }

      expect(second).to be_within(0.01).of(first / 4)
    end

    it "never gets louder than a file can hold, and sounds the same every time" do
      chord = %w[A2 E3 A3 C4 E4].map { |name| note(name) }

      expect(Sound.samples(chord).map(&:abs).max).to be_within(0.001).of(Sound::LOUDEST)
      expect(Sound.samples(chord)).to eq(Sound.samples(chord))
    end

    it "leaves silence alone" do
      expect(Sound.evened_out([0.0, 0.0])).to eq([0.0, 0.0])
    end

    it "writes a WAV file with everything in it" do
      file = Sound.wav([0.0, 1.0, -1.0])

      expect(file[0, 4]).to eq("RIFF")
      expect(file[4, 4].unpack1("V")).to eq(file.bytesize - 8)
      expect(file[-6..].unpack("s<*")).to eq([0, 32_767, -32_767])
    end
  end
end
