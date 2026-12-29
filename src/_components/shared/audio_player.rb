# Usage: <%= render Shared::AudioPlayer.new(file: "post-slug/recording.mp3", title: "What it is") %>
# Files live in src/audio/posts.
class Shared::AudioPlayer < Bridgetown::Component
  def initialize(file:, title:)
    @file = file
    @title = title
    path = File.join(Bridgetown::Current.site.source, "audio", "posts", file)
    raise "AudioPlayer: file not found: #{file}" unless File.exist?(path)
  end

  attr_reader :title

  def src = "#{Bridgetown::Current.site.base_path}/audio/posts/#{@file}"
end
