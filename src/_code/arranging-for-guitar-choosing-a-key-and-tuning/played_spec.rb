# frozen_string_literal: true

require_relative "played"
require_relative "basics"
require_relative "../arranging-for-guitar/hearing"

module Arranging
  RSpec.describe "What the recordings play: choosing a key and tuning" do
    include Hearing

    it "plays the Mountain King as it's written in the post, four measures of four beats" do
      notes = played(:mountain_king_in_a_minor)

      expect(names(notes)).to eq(Fingering::MOUNTAIN_KING)
      expect(notes.each_cons(2).all? { |one, following| one.stop == following.start }).to be(true)
      expect(notes.last.stop).to eq(16)
    end

    it "ends on all three A's at once" do
      notes = played(:three_as)

      expect(names(notes)).to eq(%w[A2 A3 A4 A2 A3 A4])
      expect(notes.last(3).map(&:start).uniq.size).to eq(1)
    end

    it "waits before the last note of the major scale" do
      *, seventh, home = played(:major_scale)

      expect([seventh, home].map(&:name)).to eq(%w[B4 C5])
      expect(home.start).to be > seventh.stop
    end

    it "goes up both minor scales of the post" do
      scales = [Basics.scale("C#4", Basics::MINOR), Basics.scale("D4", Basics::MINOR)]

      expect(names(played(:minor_scales))).to eq(scales.flatten)
    end
  end
end
