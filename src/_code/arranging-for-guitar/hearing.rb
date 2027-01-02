# frozen_string_literal: true

require_relative "recordings"

module Arranging
  # For the specs of a post's recordings: what one is made of, without playing it.
  module Hearing
    def played(name)
      made = nil
      allow(Sound).to receive(:samples) { |notes, **| made = notes }
      allow(RealGuitar).to receive(:of_notes) { |notes, **| made = notes }
      Recordings.public_send(name)
      made
    end

    def names(notes) = notes.map(&:name)
  end
end
