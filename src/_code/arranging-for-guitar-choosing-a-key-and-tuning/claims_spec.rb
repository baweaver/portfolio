# frozen_string_literal: true

require_relative "fingering"
require_relative "bells"
require_relative "grips"
require_relative "../../../spec/support/claim_helper"

module Arranging
  RSpec.describe "Article claims: Choosing a Key and Tuning" do
    include ClaimHelper

    it "ways to play the Mountain King" do
      ways = Fingering.ways(Fingering::MOUNTAIN_KING)
      claim("ways to play the Mountain King") { format("%.0f billion", ways / 1e9) }.equals("70 billion")
    end

    it "keys and tunings" do
      claim("keys and tunings") { Bells.homes.size }.equals(24)
    end

    it "homes that fall" do
      claim("homes that fall") { Bells.falling_homes.size }.equals(8)
    end

    it "fingers for the last bell" do
      guitar = Guitar.new(tuning: Guitar::DROP_D)
      grip = Grips.easiest(Grips.octaves(Pitch.number("D2")), guitar:)

      claim("fingers for the last bell") { grip.reject(&:open?).size == 1 ? "a single finger" : "more" }.equals("a single finger")
    end
  end
end
