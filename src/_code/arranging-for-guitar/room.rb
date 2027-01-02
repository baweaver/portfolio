# frozen_string_literal: true

require "tempfile"
require_relative "sound"

module Arranging
  # The guitar in RealGuitar was recorded where nothing echoes at all. This puts it into a small hall: thousands of
  # faint reflections that run together, duller and duller, until they're gone.
  module Room
    # Seconds until the first reflection comes back, until they're at their strongest, and until they've died away.
    BEFORE = 0.012
    GATHERING = 0.03
    LASTS = 1.8
    # How much of the brightness is gone when they've died away, from 0 to 1.
    DULLED = 0.93
    # How much of the sound in the end is the room. A note that sounds alone gets less of it, because it can hear its own
    # echo: the two swell and fade against each other.
    SHARE = 0.22
    FOR_A_TUNE = 0.08

    module_function

    # What you'd hear if somebody clapped.
    def clap
      random = Random.new(1)
      dull = 0.0
      echoes = Array.new((LASTS * Sound::RATE).round) do |at|
        passed = at.fdiv(Sound::RATE)
        smoothing = 0.5 + (DULLED - 0.5) * passed / LASTS
        dull = dull * smoothing + random.rand(-1.0..1.0) * (1 - smoothing)
        dull * [passed / GATHERING, 1.0].min * Sound::SILENCE**(passed / LASTS)
      end
      as_strong_as_one([0.0] * (BEFORE * Sound::RATE).round + echoes)
    end

    def as_strong_as_one(echoes)
      strength = Math.sqrt(echoes.sum { |echo| echo * echo })
      echoes.map { |echo| echo / strength }
    end

    # Writes an MP3 file with the samples in the room.
    def write(samples, file:, share: SHARE)
      Tempfile.create(["clap", ".wav"]) do |room|
        room.binmode
        room.write(Sound.wav(clap))
        room.flush
        IO.popen(%W[ffmpeg -loglevel error -y -i - -i #{room.path} -filter_complex #{filter(share)} -b:a 128k #{file}], "wb") do |ffmpeg|
          ffmpeg.write(Sound.wav(samples))
        end
      end
    end

    def filter(share)
      "[0]asplit[near][far];[far][1]afir=gtype=none:irnorm=-1[echo];" \
        "[near][echo]amix=weights=#{1 - share} #{share}:normalize=0"
    end
  end
end
