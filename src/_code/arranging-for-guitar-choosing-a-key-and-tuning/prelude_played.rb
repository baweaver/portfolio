# frozen_string_literal: true

require_relative "../arranging-for-guitar/real_guitar"
require_relative "../arranging-for-guitar/room"
require_relative "bells"
require_relative "grips"

module Arranging
  # The recordings of Rachmaninoff's prelude, on a real guitar. Write them with
  #   IOWA_GUITAR=folder ruby src/_code/arranging-for-guitar-choosing-a-key-and-tuning/prelude_played.rb
  # where the folder has the recordings that RealGuitar asks for.
  module PreludePlayed
    FOLDER = File.expand_path("../../audio/posts/arranging-for-guitar", __dir__)
    ALL = %i[opening bells_in_c_sharp_minor bells_in_d_minor louder_bells].freeze
    STANDARD = Guitar.new
    DROP_D = Guitar.new(tuning: Guitar::DROP_D)
    BELLS_A_MINUTE = 44
    # In bells.
    RINGS_ON = 3.5
    PAUSE = 0.5

    # The start of what Mertz writes with --difficulty full. Each word is a moment: the beat and, for every string that's
    # struck, the string, the fret, and how many beats it's held.
    LOUD_BELLS = "0:1/6/1+4/8/1+6/8/1 1:2/10/1+4/7/1+5/0/1 2:3/7/4.5+4/0/4.5+6/0/4"
    ANSWER = "0.5:2/3+4/3+5/0 1:1/1+2/1+3/2 1.5:1/0+2/0+3/1 2:5/1 2.5:2/4+3/0+5/4 3:5/0/1 3.5:2/2+3/0+4/2 4:6/0/2"
    LAST_ANSWER = "0.5:2/3+4/3+5/0 1:1/5+3/5+4/0 1.5:1/3+3/3+4/0 2:5/4 2.5:1/1+3/0+5/1 3:5/3 3.5:1/0/2+3/0/2+5/1/2"
    ANSWERS = { 6.0 => ANSWER, 10.0 => ANSWER, 14.0 => LAST_ANSWER }.freeze
    HALF_A_BEAT = 0.5

    module_function

    def opening
      answers = ANSWERS.flat_map { |from, text| moments(text, touch: RealGuitar::SOFT, from:) }
      moments(LOUD_BELLS, touch: RealGuitar::LOUD) + answers
    end

    def moments(text, touch:, from: 0.0)
      text.split.flat_map do |moment|
        beat, places = moment.split(":")
        places.split("+").map do |place|
          string, fret, length = place.split("/")
          place = Place.new(string: string.to_i, fret: fret.to_i)
          RealGuitar::Struck.new(place:, start: from + beat.to_f, length: (length || HALF_A_BEAT).to_f, touch:)
        end
      end
    end

    def bells_in_c_sharp_minor = on_the_lowest_string(Bells.raise_each(Bells::BELLS, guitar: STANDARD), guitar: STANDARD)
    def bells_in_d_minor = on_the_lowest_string(falling, guitar: DROP_D)

    # One note for each bell, and then three octaves.
    def louder_bells
      alone = bells_in_d_minor
      from = alone.map(&:stop).max + PAUSE
      big = falling.map { |bell| Grips.easiest(Grips.octaves(bell), guitar: DROP_D) }
      alone + bells(big).map { |one| one.with(start: one.start + from) }
    end

    def falling = Bells.falling_homes.first.bells

    # The thickest one sounds the most like a bell.
    def on_the_lowest_string(pitches, guitar:)
      bells(pitches.map { |pitch| [Place.new(string: 6, fret: pitch - guitar.lowest)] })
    end

    # The last one rings on.
    def bells(chords)
      chords.each_with_index.flat_map do |places, start|
        length = start == chords.size - 1 ? RINGS_ON : 1.0
        places.map { |place| RealGuitar::Struck.new(place:, start: start.to_f, length:, touch: RealGuitar::LOUD) }
      end
    end

    def guitar(name) = name == :bells_in_c_sharp_minor ? STANDARD : DROP_D
    def tempo(name) = name == :opening ? 60 : BELLS_A_MINUTE
    def file(name) = "#{FOLDER}/#{name.to_s.tr("_", "-")}.mp3"

    def write(name)
      samples = RealGuitar.samples(public_send(name), guitar: guitar(name), tempo: tempo(name))
      Room.write(samples, file: file(name))
    end
  end
end

if $PROGRAM_NAME == __FILE__
  wanted = ARGV.empty? ? Arranging::PreludePlayed::ALL : ARGV.map(&:to_sym)
  wanted.each { |name| Arranging::PreludePlayed.write(name) }
end
