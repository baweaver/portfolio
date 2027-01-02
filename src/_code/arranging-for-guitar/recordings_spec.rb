# frozen_string_literal: true

Dir[File.join(__dir__, "..", "arranging-for-guitar-*", "played.rb")].each { |played| require played }
require_relative "hearing"

module Arranging
  RSpec.describe Recordings do
    include Hearing

    it "reads a line with chords, rests, and notes that are held" do
      line = Recordings.line("E2+B3 - . E3")

      expect(names(line)).to eq(%w[E2 B3 E3])
      expect(line.map { |note| [note.start, note.length] }).to eq([[0.0, 2.0], [0.0, 2.0], [3.0, 1.0]])
    end

    it "plays every recording without a mistake, and for less than a minute" do
      Recordings::ALL.each do |name|
        notes = played(name)

        expect(notes.map(&:length).min).to be > 0
        expect(notes.map(&:stop).max).to be < 60
      end
    end

    it "writes an MP3 file into the site's folder" do
      allow(Recordings).to receive(:major_scale).and_return([0.0])
      expect(IO).to receive(:popen).with(array_including("ffmpeg", Recordings.file(:major_scale)), "wb").and_yield(StringIO.new)

      Recordings.write(:major_scale)
    end
  end
end
