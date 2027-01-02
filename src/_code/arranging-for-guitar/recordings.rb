# frozen_string_literal: true

require_relative "real_guitar"
require_relative "room"
require_relative "sound"

module Arranging
  # What the recordings in the posts have in common. Each post has a played.rb with its own. Write all of them with
  #   ruby src/_code/arranging-for-guitar/write_recordings.rb
  # or give the names of the ones you want. It needs ffmpeg for the MP3 files, and for those in REAL the recordings that
  # RealGuitar asks for.
  module Recordings
    PAUSE = 1.0
    ALL = []
    # Those that are played on a real guitar. The rest are on a string that's made of arithmetic.
    REAL = []
    FOLDER = File.expand_path("../../audio/posts/arranging-for-guitar", __dir__)

    module_function

    # "E2+B3 . E3" with a word for each step, "+" for notes that are struck together, "." for a rest, and "-" to hold.
    def line(text, step: 1.0)
      words = text.split
      words.each_with_index.flat_map do |word, place|
        held = 1 + words.drop(place + 1).take_while { |later| later == "-" }.size
        names = %w[. -].include?(word) ? [] : word.split("+")
        names.map { |name| Note.new(pitch: Pitch.number(name), start: place * step, length: held * step) }
      end
    end

    # One passage after another, with some quiet between them.
    def in_turn(*passages)
      passages.reduce([]) do |played, passage|
        first = passage.map(&:start).min
        from = played.empty? ? 0 : played.map(&:stop).max + PAUSE
        played + passage.map { |note| note.with(start: note.start - first + from) }
      end
    end

    def notes(others) = others.map { |one| Note.new(pitch: one.pitch, start: one.start.to_f, length: one.length.to_f) }

    def in_beats(others, beat:)
      notes(others).map { |note| note.with(start: note.start / beat, length: note.length / beat) }
    end

    # The same notes, each until the next one starts.
    def sung(others)
      line = others.sort_by(&:start)
      line.zip(line.drop(1)).map { |one, following| one.with(length: following ? following.start - one.start : 1.0) }
    end

    def file(name) = "#{FOLDER}/#{name.to_s.tr("_", "-")}.mp3"

    # Each note until the end of its beat at least, as the strings of a guitar ring into each other.
    def let_ring(notes, beats: 1.0) = notes.map { |note| note.with(length: [note.length, beats].max) }

    def write(name)
      return Room.write(public_send(name), file: file(name), share: Room::FOR_A_TUNE) if REAL.include?(name)

      IO.popen(%W[ffmpeg -loglevel error -y -i - -b:a 64k #{file(name)}], "wb") do |ffmpeg|
        ffmpeg.write(Sound.wav(public_send(name)))
      end
    end
  end
end
