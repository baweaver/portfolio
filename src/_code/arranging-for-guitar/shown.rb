# frozen_string_literal: true

# Holds an article to what it shows. Every "# =>" at the end of a method has to be what that method returns, and every
# segment of an output.txt has to be what the method of the same name returns.
module Arranging
  module Shown
    METHOD = /^( *)def (\w+)\n(.*?)^\1end$/m
    RESULT = /^ *# => .*(?:\n *#    .*)*/
    SEGMENT = /^# segment: (\w+)\n(.*?)^# end: \1$/m

    LISTING = /^( *)# segment: (\w+)\n(.*?)^\1# end: \2$/m
    # Longer lines run out of the box that the site puts them in.
    WIDEST = 86

    module_function

    # Method name => the value in its "# =>" comment.
    def results(path)
      File.read(path, encoding: "UTF-8").scan(METHOD).filter_map { |_, name, body|
        comment = body[RESULT] or next
        [name.to_sym, eval(comment.gsub(/^ *# (?:=>)?/, ""))] # rubocop:disable Security/Eval
      }.to_h
    end

    # Lines of a listing that a reader would have to scroll sideways for.
    def too_wide(path)
      File.read(path, encoding: "UTF-8").scan(LISTING).flat_map { |indent, _, code|
        code.lines(chomp: true).map { |line| line.delete_prefix(indent) }.select { |line| line.size > WIDEST }
      }
    end

    # Method name => the text that the article shows for it.
    def outputs(path)
      File.read(path, encoding: "UTF-8").scan(SEGMENT).to_h { |name, text| [name.to_sym, text.chomp] }
    end
  end
end

RSpec.shared_examples "code that shows what it returns" do |file, modules|
  it "fits on the page" do
    expect(Arranging::Shown.too_wide(file)).to be_empty
  end

  Arranging::Shown.results(file).each do |name, shown|
    it "returns what the comment in ##{name} says" do
      owner = modules.find { |candidate| candidate.respond_to?(name) }
      expect(owner.public_send(name)).to eq(shown)
    end
  end
end

RSpec.shared_examples "output that came from the code" do |file, modules|
  Arranging::Shown.outputs(file).each do |name, shown|
    it "prints what the article shows for ##{name}" do
      owner = modules.find { |candidate| candidate.respond_to?(name) }
      expect(owner.public_send(name)).to eq(shown)
    end
  end
end
