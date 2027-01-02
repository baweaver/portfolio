# frozen_string_literal: true

require_relative "shown"
require_relative "ran"

module Arranging
  RSpec.describe Ran do
    let(:text) do
      <<~TAB
        Tuning: D A D G B E   Capo: 0   Transposed: -1
           1
        E |14---------|0-|
        B |--------10-|--|
        G |-----11----|--|
        D |0--0-------|--|
        A |-----------|--|
        D |-----------|0-|
      TAB
    end

    it "reads each column from the lowest note up, also with frets of two digits" do
      names = Ran.moments(text).map { |moment| moment.map { |note| Pitch.name(note) } }

      expect(names).to eq([%w[D3 F#5], %w[D3], %w[F#4], %w[A4], %w[D2 E4]])
    end

    it "reads the tuning from the first string down, and how far the music moved" do
      expect(Ran.tuning(text)).to eq(%w[E B G D A D])
      expect(Ran.moved(text)).to eq(-1)
    end
  end
end
