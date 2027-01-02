# frozen_string_literal: true

# Writes the MP3 files of the recordings in the posts, all of them or the ones that you name.
require_relative "recordings"

Dir[File.join(__dir__, "..", "arranging-for-guitar-*", "played.rb")].each { |played| require played }

wanted = ARGV.empty? ? Arranging::Recordings::ALL : ARGV.map(&:to_sym)
wanted.each { |name| Arranging::Recordings.write(name) }
