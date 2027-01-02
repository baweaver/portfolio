# frozen_string_literal: true

require_relative "music"

module Arranging
  # Reads what Mertz printed for a post, so that the specs can hold it against the music without running the gem.
  module Ran
    SEGMENT = /^# segment: (\w+)\n(.*?)^# end: \1$/m
    LINE = /^([A-G]#?) +\|(.*)\|$/

    module_function

    def printed(path) = File.read(path, encoding: "UTF-8").scan(SEGMENT).to_h { |name, text| [name.to_sym, text] }

    # How many half steps Mertz moved the music, and what it tuned the strings to, from the first to the sixth.
    def moved(text) = text[/Transposed: ([+-]\d+)/, 1].to_i

    def tuning(text) = text[/Tuning: ((?:[A-G]#? ){6})/, 1].split.reverse

    # The notes of each column, from left to right. The strings are the usual ones, or with the sixth at D.
    def moments(text)
      open = Guitar.new(tuning: tuning(text).last == "D" ? Guitar::DROP_D : Guitar::STANDARD).tuning.values
      text.scan(LINE).each_slice(6).flat_map do |six|
        rows = six.map { |_, frets| places(frets) }
        rows.zip(open).flat_map { |row, string| row.map { |place, fret| [place, string + fret] } }
          .group_by(&:first).sort.map { |_, notes| notes.map(&:last).sort }
      end
    end

    # Where each fret begins, since frets of two digits are lined up on the left.
    def places(row)
      row.to_enum(:scan, /\d+/).map { Regexp.last_match }.map { |fret| [fret.begin(0), fret[0].to_i] }
    end
  end
end

RSpec.shared_examples "what Mertz printed" do |file|
  Arranging::Ran.printed(file).each do |name, text|
    it "fits on the page: #{name}" do
      expect(text.lines(chomp: true).select { |line| line.size > Arranging::Shown::WIDEST }).to be_empty
    end
  end
end
