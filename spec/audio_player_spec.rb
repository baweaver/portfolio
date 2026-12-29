# frozen_string_literal: true

require "spec_helper"
require "bridgetown"

module Shared; end
require_relative "../src/_components/shared/audio_player"

RSpec.describe Shared::AudioPlayer do
  let(:file) { "introducing-mertz-and-rosettab/italian-polka.mp3" }

  before do
    site = double("site", source: File.expand_path("../src", __dir__), base_path: "")
    allow(Bridgetown::Current).to receive(:site).and_return(site)
  end

  it "points at the recording" do
    player = described_class.new(file: file, title: "The polka")

    expect(player.src).to eq("/audio/posts/introducing-mertz-and-rosettab/italian-polka.mp3")
    expect(player.title).to eq("The polka")
  end

  it "raises when the recording is missing" do
    expect { described_class.new(file: "nope.mp3", title: "Nope") }.to raise_error(/file not found: nope.mp3/)
  end
end
