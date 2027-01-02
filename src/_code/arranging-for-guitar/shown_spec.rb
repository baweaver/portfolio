# frozen_string_literal: true

require "tempfile"
require_relative "shown"

module Arranging
  RSpec.describe Shown do
    def file(text) = Tempfile.create("shown").tap { |one| one.write(text) && one.flush }.path

    it "reads what a comment promises, over several lines" do
      path = file("  def bells\n    ring\n    # => [\"A\",\n    #     \"B\"]\n  end\n")

      expect(Shown.results(path)).to eq(bells: %w[A B])
    end

    it "reads the text of each output" do
      expect(Shown.outputs(file("# segment: tab\nE|-0-|\n# end: tab\n"))).to eq(tab: "E|-0-|")
    end

    it "finds lines that are too wide, without their indentation" do
      wide, fine = "x" * (Shown::WIDEST + 1), "x" * Shown::WIDEST

      expect(Shown.too_wide(file("  # segment: a\n  #{wide}\n  #{fine}\n  # end: a\n"))).to eq([wide])
    end
  end
end
