# frozen_string_literal: true

# Runs Mertz itself for the posts and writes down what it prints, as mertz.txt next to each mertz.yml:
#   ruby src/_code/arranging-for-guitar/run_mertz.rb FOLDER_WITH_THE_MUSIC [part of a post's name]
# It needs the gem. MERTZ can say how to start another one, such as a checkout: MERTZ="ruby -Ilib exe/mertz"
require "open3"
require "yaml"

music = File.expand_path(ARGV.fetch(0))
folders = Dir[File.join(__dir__, "..", "{arranging-for-guitar-*,introducing-mertz-and-rosettab}", "mertz.yml")]
folders.select! { |path| path.include?(ARGV[1]) } if ARGV[1]

folders.each do |path|
  shown = YAML.load_file(path).map do |name, run|
    command = run.fetch("run")
    printed, trouble, status = Open3.capture3("#{ENV.fetch("MERTZ", "mertz")} #{command.delete_prefix("mertz ")}", chdir: music)
    abort "#{command}\n#{trouble}" unless status.success?

    lines = printed.lines
    kept = run.fetch("lines", ["1-#{lines.size}"]).map { |range| lines[Range.new(*range.split("-").map { |line| line.to_i - 1 })].join }
    "# segment: #{name}\n$ #{command}\n#{kept.join("...\n").rstrip}\n# end: #{name}\n"
  end
  File.write(File.join(File.dirname(path), "mertz.txt"), shown.join("\n"))
end
