# frozen_string_literal: true

require "spec_helper"
require_relative "../../../spec/support/claim_helper"

RSpec.describe "Article claims: Introducing Mertz and Rosettab" do
  include ClaimHelper

  let(:printed) { File.read(File.join(__dir__, "mertz.txt"), encoding: "UTF-8") }
  let(:kept) { printed.match(/(\d+) of (\d+) notes/).captures.map(&:to_i) }

  it "notes kept" do
    claim("notes kept") { kept.first }.equals(263)
  end

  it "notes in the original" do
    claim("notes in the original") { kept.last }.equals(339)
  end

  it "moved the whole piece down by a half step" do
    expect(printed).to include("Transposed: -1")
  end

  it "starts on an open B, since the tune starts on a C and moved down by a half step" do
    expect(printed).to match(/^B \|0-/)
  end
end
