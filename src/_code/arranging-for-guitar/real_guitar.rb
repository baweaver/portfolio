# frozen_string_literal: true

require_relative "sound"

module Arranging
  # Plays places on a guitar with recordings of a real one: a Raimundo 118 with nylon strings, played by Brian Penkrot
  # for the Musical Instrument Samples of the University of Iowa, which may be used for any project:
  # https://theremin.music.uiowa.edu/MISguitar.html
  #
  # They aren't in this repository. Unpack Guitar.mono.1644.1.zip and say where it is with IOWA_GUITAR=folder.
  module RealGuitar
    # A place that's struck at a beat and held for so many, LOUD or SOFT.
    Struck = Data.define(:place, :start, :length, :touch) do
      def stop = start + length
    end

    # Where one note is in a file, and how high it came out, in half steps.
    Take = Data.define(:samples, :pitch)

    LOUD = :loud
    MEDIUM = :medium
    HARD = :hard
    SOFT = :soft
    # Which recordings those are. The three high strings get a bit sharp when they're struck as hard as they can be. The
    # softest recordings are so quiet that they'd turn gritty when they're made louder, so the medium ones are used.
    RECORDED = { LOUD => ->(string) { string > 3 ? "ff" : "mf" }, MEDIUM => ->(_) { "mf" }, HARD => ->(_) { "ff" }, SOFT => ->(_) { "mf" } }.freeze
    # How loud each one ends up, since the quiet chords of a prelude can't be as quiet as the real ones in a headphone.
    LEVELS = { LOUD => 1.0, MEDIUM => 1.0, HARD => 1.0, SOFT => 0.3 }.freeze
    # And next to a tune, what accompanies it.
    UNDER_A_TUNE = 0.55
    STRINGS = { 1 => "sul_E", 2 => "sulB", 3 => "sulG", 4 => "sulD", 5 => "sulA", 6 => "sulE" }.freeze
    FLATS = { "Db" => "C#", "Eb" => "D#", "Gb" => "F#", "Ab" => "G#", "Bb" => "A#" }.freeze

    # In samples, unless it says seconds. A window is a twentieth of a second.
    WINDOW = Sound::RATE / 20
    APART = 26
    SPARE = 3
    LISTENED_TO = 8192
    # To be in tune with another string it takes a closer listen. Two strings that are off by a hair make a sound that
    # swells and fades. These are seconds after the attack, each pair further apart than the last.
    CLOSER = [[0.3, 0.4], [0.3, 0.8], [0.3, 1.3]].freeze
    # In samples.
    GLANCE = 8820
    ATTACK_OVER = 6615
    SILENT = 3.0
    # As a share of how often the lowest note of a file swings.
    UNDER_THE_NOTE = 0.7
    # As a share of the loudest sample around it, for the first one of a note.
    STRUCK = 0.25
    # The whole guitar is a bit flat, in half steps.
    FLAT = 0.17
    # How much a wave has to look like itself to be a note.
    ALIKE = 0.93
    FADE_IN = 441
    RUN_UP = 8820
    HIGHEST_FRET = 14
    # How many times the difference from one sample to the next is taken, which leaves only what is very high.
    NOISE_ORDER = 4
    # In half steps, with some room for how flat the guitar is.
    NEIGHBORS = 2.5
    OUT_OF_REACH = 100.0
    # Seconds.
    RELEASE = 0.14
    BRUSH = 0.012
    TAIL = 1.6

    module_function

    def folder = ENV.fetch("IOWA_GUITAR")

    # Notes that don't say where to play them, as Sound.samples takes them. loudness tells how loud each is, from 0 to 1.
    def of_notes(notes, tempo: 60, loudness: ->(_note) { 1.0 })
      struck = notes.to_h do |note|
        place, touch = cleanest(note.pitch)
        [Struck.new(place:, start: note.start, length: note.length, touch:), loudness.(note)]
      end
      samples(struck.keys, guitar: Guitar.new, tempo:, loudness: struck)
    end

    # A tab that Mertz wrote with -o tab.json.
    def of_tab(tab)
      beat = tab.fetch("beat").to_f
      struck = tab.fetch("steps").flat_map { |step| step["notes"].map { |note| [step["at"], note] } }.to_h do |at, note|
        place = Place.new(string: 6 - note["string"], fret: note["fret"])
        [
          Struck.new(place:, start: at / beat, length: (note["stop"] - at) / beat, touch: cleaner_touch(place)),
          note["tune"] ? 1.0 : UNDER_A_TUNE
        ]
      end
      tuning = tab.fetch("tuning").reverse.each.with_index(1).to_h { |pitch, string| [string, Pitch.name(pitch)] }
      samples(struck.keys, guitar: Guitar.new(tuning:), tempo: tab.dig("tempos", 0, 1), loudness: struck)
    end

    # The string and the touch with the least noise around the note: the hiss of the microphones, which a string that's
    # played hard is further above, and the crack of one that's played so hard that it hits the frets. Nothing takes the
    # noise out, since that takes some of the guitar with it.
    def cleanest(pitch)
      @cleanest ||= {}
      @cleanest[pitch] ||= begin
        places = Guitar.new.places(pitch).select { |place| place.fret <= HIGHEST_FRET }
        places = [place_for(pitch)] if places.empty?
        places.product([MEDIUM, HARD]).max_by { |place, touch| over_the_noise(take(place, touch:)) }
      end
    end

    def cleaner_touch(place) = [MEDIUM, HARD].max_by { |touch| over_the_noise(take(place, touch:)) }

    # In decibels, for as long as most notes last. A nylon string has little to say that high up.
    def over_the_noise(take)
      heard = take.samples.first(Sound::RATE * 3 / 4)
      high = NOISE_ORDER.times.reduce(heard) { |sound, _| sound.each_cons(2).map { |one, other| other - one } }
      20 * Math.log10(strength(heard) / (strength(high) + 1e-9))
    end

    # Where the string is the longest. A piano goes past both ends of a guitar, and there the closest string is made to.
    def place_for(pitch)
      string, open = Guitar.new.tuning.find { |_, open| open <= pitch } || Guitar.new.tuning.min_by(&:last)
      Place.new(string:, fret: pitch - open)
    end

    def samples(struck, guitar:, tempo: 60, loudness: ->(_struck) { 1.0 })
      beat = 60.0 / tempo
      mixed = Array.new(((struck.map(&:stop).max * beat + TAIL) * Sound::RATE).ceil, 0.0)
      struck.group_by(&:start).each_value do |chord|
        chord.sort_by { |one| -one.place.string }.each_with_index do |one, place|
          first = ((one.start * beat + place * BRUSH) * Sound::RATE).round
          add(mixed, note(one, guitar:, seconds: one.length * beat), first:, loudness: loudness[one])
        end
      end
      Sound.evened_out(mixed)
    end

    def add(mixed, sound, first:, loudness: 1.0)
      sound.first(mixed.size - first).each_with_index { |sample, at| mixed[first + at] += sample * loudness }
    end

    def note(one, guitar:, seconds:)
      wanted = guitar.pitch(one.place)
      take = take(one.place, touch: one.touch)
      sound = tuned(take.samples, by: wanted - take.pitch, wanted: ((seconds + RELEASE) * Sound::RATE).round)
      level = LEVELS.fetch(one.touch) / strength(sound.first(Sound::RATE / 2))
      stopped(sound, after: (seconds * Sound::RATE).round).map { |sample| sample * level }
    end

    # The recording of that string at that fret, or one from nearby if that one swells after it was struck. A fret further
    # away is as bad as a decibel of that.
    def take(place, touch:)
      wanted = Pitch.number(Guitar::STANDARD.fetch(place.string)) + place.fret
      takes(place.string, RECORDED.fetch(touch).(place.string)).min_by do |take|
        away = (take.pitch - wanted).abs
        away > NEIGHBORS ? OUT_OF_REACH + away : away + swelling(take)
      end
    end

    # By how many decibels it gets louder again at the most, in tenths of a second. A string should only get softer.
    def swelling(take)
      @swelling ||= {}.compare_by_identity
      @swelling[take] ||= begin
        levels = take.samples.drop(WINDOW).first(Sound::RATE * 3 / 2).each_slice(WINDOW * 2).map do |window|
          20 * Math.log10(strength(window) + 1)
        end
        levels.each_cons(2).map { |one, other| [other - one, 0].max }.max || OUT_OF_REACH
      end
    end

    def takes(string, recorded)
      @takes ||= {}
      @takes[[string, recorded]] ||= Dir["#{folder}/Guitar.#{recorded}.#{STRINGS.fetch(string)}.*.aif"].flat_map do |file|
        cut(read(file), within: range(file))
      end
    end

    # Without the rumble of the building, which is below the lowest note and louder than what's left of it after a while.
    def read(file)
      rumble = "highpass=f=#{(Sound.swings(range(file).first) * UNDER_THE_NOTE).round}"
      filters = ([rumble] * 3).join(",")
      decoder = %W[ffmpeg -v error -i #{file} -af #{filters} -ac 1 -ar #{Sound::RATE} -f f32le -]
      IO.popen(decoder, "rb", &:read).unpack("e*").map { |sample| sample * Sound::SIXTEEN_BITS }
    end

    # "Guitar.ff.sulE.E2B2.aif" goes from E2 to B2.
    def range(file)
      names = File.basename(file, ".aif").split(".").last.scan(/([A-G]b?)(\d)/)
      pitches = names.map { |letter, octave| Pitch.number("#{FLATS.fetch(letter, letter)}#{octave}") }
      pitches.first..pitches.last
    end

    # The notes of a file, one for each pitch. They come one after another, and each dies away before the next. A start
    # in the middle of a note, where a finger squeaked, has the same pitch as what came before.
    def cut(samples, within:)
      starts = beginnings(samples, count: within.size + SPARE)
      pieces = starts.zip(starts.drop(1) << samples.size)
        .select { |start, stop| stop - start > ATTACK_OVER + LISTENED_TO }
        .map { |start, stop| [start, stop, heard(samples[start + ATTACK_OVER, LISTENED_TO], within:)] }
      pieces
        .select { |_, _, pitch| pitch && within.cover?((pitch + FLAT).round) }
        .chunk_while { |one, other| (one.last - other.last).abs < 0.5 }
        .map { |same| exactly(above_the_rumble(samples, same.first[0]...same.last[1], pitch: same.first.last), pitch: same.first.last) }
        .group_by { |take| (take.pitch + FLAT).round }
        .map { |_, same| same.max_by { |take| take.samples.size } }
    end

    # A higher note than the lowest of its file still has the part of the rumble that's between the two. It comes in
    # bursts, and sounds like a worn record. The filter starts a bit early, so that it has settled when the note comes.
    def above_the_rumble(samples, part, pitch:)
      early = [part.begin, RUN_UP].min
      cut_off = Sound.swings(pitch) * UNDER_THE_NOTE
      3.times.reduce(samples[part.begin - early...part.end]) { |sound, _| high_pass(sound, cut_off) }.drop(early)
    end

    # Butterworth's filter with two poles.
    def high_pass(samples, hertz)
      turn = 2 * Math::PI * hertz / Sound::RATE
      width = Math.sin(turn) / Math.sqrt(2)
      here = (1 + Math.cos(turn)) / 2 / (1 + width)
      back, further = 2 * Math.cos(turn) / (1 + width), (width - 1) / (1 + width)
      one = two = heard = before = 0.0
      samples.map do |sample|
        now = here * (sample - 2 * one + two) + back * heard + further * before
        two, one = one, sample
        before, heard = heard, now
        now
      end
    end

    # Where it gets louder the most, in windows that aren't too close to each other.
    def beginnings(samples, count:)
      levels = samples.each_slice(WINDOW).map { |window| strength(window) + SILENT }
      jumps = (0...levels.size - 1).sort_by do |at|
        louder = levels[at, 2].max
        -Math.log(louder / (at.zero? ? SILENT : levels[[at - 2, 0].max...at].min)) * Math.log(louder)
      end
      found = jumps.each_with_object([]) do |at, picked|
        picked << at if picked.size < count && picked.none? { |other| (other - at).abs < APART }
      end
      found.sort.map { |at| attack(samples, around: at * WINDOW) }
    end

    # The very first samples of a note.
    def attack(samples, around:)
      from = [around - WINDOW, 0].max
      nearby = samples[from, WINDOW * 3]
      loudest = nearby.map(&:abs).max
      [from + nearby.index { |sample| sample.abs >= loudest * STRUCK } - FADE_IN, 0].max
    end

    # A wave looks most like itself after one swing, so try every length that it could have. nil if it isn't a note.
    def heard(window, within:)
      shortest = (Sound::RATE / Sound.swings(within.last + 1)).floor
      longest = (Sound::RATE / Sound.swings(within.first - 1)).ceil
      alike = (shortest - 1..longest + 1).to_h { |swing| [swing, likeness(window, swing)] }
      best = (shortest..longest).max_by { |swing| alike[swing] }
      return if alike[best] < ALIKE

      before, at, after = alike.values_at(best - 1, best, best + 1)
      pitch_of(best + top(before, at, after))
    end

    def pitch_of(swing) = Pitch.number("A4") + Pitch::OCTAVE * Math.log2(Sound::RATE / swing / Sound::CONCERT_A)

    # Where a curve through three points is at its highest, seen from the one in the middle.
    def top(before, at, after) = (0.5 * (before - after) / (before - 2 * at + after)).clamp(-0.5, 0.5)

    # What another string would have to agree with is the note itself or the octave in it, whichever is stronger.
    def exactly(samples, pitch:)
      overtone = [1, 2].max_by { |times| turned(samples, Sound.swings(pitch) * times, seconds: CLOSER[0][0]).abs }
      hertz = CLOSER.reduce(Sound.swings(pitch) * overtone) do |guess, (early, late)|
        break guess if samples.size < late * Sound::RATE + GLANCE

        turn = turned(samples, guess, seconds: late) / turned(samples, guess, seconds: early)
        guess + turn.arg / (2 * Math::PI * (late - early))
      end
      Take.new(samples:, pitch: pitch_of(Sound::RATE / (hertz / overtone)))
    end

    # How strong a wave is in the samples, and how far around it has got. If the guess is right it gets no further.
    def turned(samples, hertz, seconds:)
      first = (seconds * Sound::RATE).round
      step = -2 * Math::PI * hertz / Sound::RATE
      (first...first + GLANCE).sum(0i) do |at|
        fade = 1 - Math.cos(2 * Math::PI * (at - first) / GLANCE)
        Complex.polar(samples[at] * fade, step * at)
      end
    end

    def likeness(window, swing)
      together = here = there = 0.0
      (0...window.size - swing).step(2) do |at|
        one, other = window[at], window[at + swing]
        together += one * other
        here += one * one
        there += other * other
      end
      together / Math.sqrt(here * there + 1)
    end

    # Plays it faster or slower until it's in tune.
    def tuned(samples, by:, wanted:)
      speed = 2**(by / Pitch::OCTAVE.to_f)
      last = [((samples.size - 3) / speed).floor, wanted].min
      Array.new(last) do |at|
        place = at * speed
        between(samples, place.floor, place - place.floor)
      end
    end

    # A smooth curve through four samples.
    def between(samples, at, share)
      before, here, following, later = samples[at.zero? ? 0 : at - 1], samples[at], samples[at + 1], samples[at + 2]
      bend = 2 * before - 5 * here + 4 * following - later
      twist = 3 * (here - following) + later - before
      here + 0.5 * share * (following - before + share * (bend + share * twist))
    end

    def stopped(sound, after:)
      fade = sound.size - after
      sound.each_with_index.map do |sample, at|
        sample *= at.fdiv(FADE_IN) if at < FADE_IN
        at < after ? sample : sample * (1 + Math.cos(Math::PI * (at - after) / fade)) / 2
      end
    end

    def strength(samples) = Math.sqrt(samples.sum { |sample| sample * sample } / samples.size.to_f)
  end
end
