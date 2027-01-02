# frozen_string_literal: true

require_relative "music"

module Arranging
  # Plays notes on a plucked string that's made of arithmetic, for the recordings in the posts. It's a small version of
  # the synthesizer in Mertz, and the method is Karplus and Strong's: https://doi.org/10.2307/3680062
  module Sound
    RATE = 44_100
    CONCERT_A = 440.0
    # Seconds until the lowest string has died away, and how much sooner that is for every half step up.
    LOWEST_LASTS = 6.5
    LASTS_LESS = 0.055
    LOWEST = Pitch.number("E2")
    SILENCE = 0.001
    # Seconds in which a string goes quiet when it's stopped, and of silence at the end.
    RELEASE = 0.08
    TAIL = 0.4
    # A fifth of the way along the string.
    PLUCKING_POINT = 5
    # How much of the noise of a fingertip there is, next to the string that it pulls to the side.
    TOUCH = 0.35
    SOFTNESS = 3
    # Averaging two samples takes half a sample, and some room is left for tuning the string.
    AVERAGING = 0.5
    TUNING_ROOM = 0.3
    LOUDEST = 0.89
    SIXTEEN_BITS = 32_767

    module_function

    def swings(pitch) = CONCERT_A * 2**((pitch - Pitch.number("A4")) / 12.0)

    # Notes in beats, or in seconds at the usual tempo of 60 beats a minute. loudness tells how loud a note is, from 0 to 1.
    def samples(notes, tempo: 60, loudness: ->(_note) { 1.0 })
      beat = 60.0 / tempo
      mixed = Array.new(((notes.map(&:stop).max * beat + TAIL) * RATE).ceil, 0.0)
      notes.group_by(&:pitch).each do |pitch, struck|
        string = pluck(pitch, seconds: struck.map(&:length).max * beat + RELEASE)
        struck.each { |note| add(mixed, string, note:, beat:, loudness: loudness.(note)) }
      end
      evened_out(mixed)
    end

    def evened_out(mixed)
      loudest = mixed.map(&:abs).max
      loudest.zero? ? mixed : mixed.map { |sample| sample * LOUDEST / loudest }
    end

    def add(mixed, string, note:, beat:, loudness:)
      first = (note.start * beat * RATE).round
      held = (note.length * beat * RATE).round
      fade = (RELEASE * RATE).round
      string.first(held + fade).each_with_index do |sample, at|
        level = at < held ? 1.0 : 1.0 - (at - held).fdiv(fade)
        mixed[first + at] += sample * loudness * level
      end
    end

    # A handful of noise goes round and round, one trip for each swing, and every trip takes a little off.
    def pluck(pitch, seconds:)
      trip = RATE / swings(pitch)
      size = (trip - AVERAGING - TUNING_ROOM).floor
      late = trip - AVERAGING - size
      lasts = LOWEST_LASTS - LASTS_LESS * (pitch - LOWEST)
      go_round(
        handful(size, seed: pitch),
        samples: (seconds * RATE).ceil,
        tuning: (1 - late) / (1 + late),
        kept: SILENCE**(1 / (swings(pitch) * lasts))
      )
    end

    def go_round(string, samples:, tuning:, kept:)
      last = before = tuned = 0.0
      Array.new(samples) do |at|
        now = string[at % string.size]
        softened = kept * (now + last) / 2
        tuned = tuning * (softened - tuned) + before
        last, before = now, softened
        string[at % string.size] = tuned
        now
      end
    end

    def handful(size, seed:)
      random = Random.new(seed)
      noise = Array.new(size) { random.rand(-1.0..1.0) }
      SOFTNESS.times { noise = noise.zip(noise.rotate(-1)).map { |sample, other| (sample + other) / 2 } }
      noise = noise.zip(noise.rotate(-size / PLUCKING_POINT)).map { |sample, reflected| sample - reflected }
      leveled(leveled(noise).zip(leveled(pulled(size))).map { |touch, pull| TOUCH * touch + pull })
    end

    # A string that's held to the side has a corner where the finger is.
    def pulled(size)
      corner = size.fdiv(PLUCKING_POINT)
      Array.new(size) { |at| at < corner ? at / corner : (size - at) / (size - corner) }
    end

    # Around zero, and as strong as any other.
    def leveled(samples)
      middle = samples.sum / samples.size
      strength = Math.sqrt(samples.sum { |sample| (sample - middle)**2 } / samples.size)
      samples.map { |sample| (sample - middle) / strength }
    end

    # A WAV file, mono.
    def wav(samples)
      sound = samples.map { |sample| (sample.clamp(-1.0, 1.0) * SIXTEEN_BITS).round }.pack("s<*")
      format = [1, 1, RATE, RATE * 2, 2, 16].pack("vvVVvv")
      body = "WAVEfmt ".b + [format.bytesize].pack("V") + format + "data".b + [sound.bytesize].pack("V") + sound
      "RIFF".b + [body.bytesize].pack("V") + body
    end
  end
end
