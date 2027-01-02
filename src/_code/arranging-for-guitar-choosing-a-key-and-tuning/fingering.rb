# frozen_string_literal: true

require_relative "../arranging-for-guitar/music"

module Arranging
  module Fingering
    # segment: in_the_hall
    # In the Hall of the Mountain King, by Grieg. He wrote it lower, with its home on B.
    MOUNTAIN_KING = %w[
      A2 B2 C3 D3 E3 C3 E3 D#3 B2 D#3 D3 A#2 D3
      A2 B2 C3 D3 E3 C3 E3 A3 G3 E3 C3 E3 G3
    ].freeze
    # end: in_the_hall

    # segment: brick_goes_up
    # Rachmaninoff's prelude, measure 23: four top notes, from the fifth one on.
    AGITATO = %w[F#4 A4 D5 F4].freeze
    # end: brick_goes_up

    module_function

    # segment: lowest_fret
    def lowest_fret(names, guitar: Guitar.new)
      choices(names, guitar:).map { |places| places.min_by(&:fret) }
    end

    # All of the places for each note.
    def choices(names, guitar:)
      names.map do |name|
        places = guitar.places(Pitch.number(name))
        places.any? ? places : raise(ArgumentError, "There's no #{name} on this guitar")
      end
    end
    # end: lowest_fret

    # segment: agreement
    def agreement(ours, theirs)
      same = ours.zip(theirs).count { |our_place, their_place| our_place == their_place }
      100.0 * same / theirs.size
    end
    # end: agreement

    # segment: travel
    # How many frets the hand goes up or down. An open string doesn't need it.
    def travel(places)
      places
        .reject(&:open?)
        .each_cons(2)
        .sum { |from, to| (to.fret - from.fret).abs }
    end
    # end: travel

    # segment: least_travel
    def least_travel(names, guitar: Guitar.new)
      return [] if names.empty?

      first, *rest = choices(names, guitar:)
      first.product(*rest).min_by { |places| travel(places) }
    end
    # end: least_travel

    # segment: count_ways
    def ways(names, guitar: Guitar.new)
      names.map { |name| guitar.places(Pitch.number(name)).size }.reduce(1, :*)
    end
    # end: count_ways

    # How a person plays the tune, with the hand at the first fret.
    def by_hand
      climb = [[5, 0], [5, 2], [5, 3], [4, 0], [4, 2], [5, 3], [4, 2]]
      sinking = [[4, 1], [5, 2], [4, 1], [4, 0], [5, 1], [4, 0]]
      top = [[3, 2], [3, 0], [4, 2], [5, 3], [4, 2], [3, 0]]
      [*climb, *sinking, *climb, *top].map { |string, fret| Place.new(string:, fret:) }
    end

    # segment: five_places
    def five_places
      Guitar.new
        .places(Pitch.number("E4"))
        .map { |place| "string #{place.string}, fret #{place.fret}" }
      # => ["string 1, fret 0", "string 2, fret 5", "string 3, fret 9",
      #     "string 4, fret 14", "string 5, fret 19"]
    end
    # end: five_places

    # segment: in_the_hall
    def in_the_hall
      Tab.render(lowest_fret(MOUNTAIN_KING).map { |place| [place] })
    end
    # end: in_the_hall

    # segment: score_the_brick
    def score_the_brick
      agreement(lowest_fret(MOUNTAIN_KING), by_hand)
      # => 100.0
    end
    # end: score_the_brick

    # segment: brick_goes_up
    def brick_goes_up
      Tab.render(lowest_fret(AGITATO).map { |place| [place] })
    end
    # end: brick_goes_up

    # segment: compare_travel
    def compare_travel
      [
        travel(lowest_fret(AGITATO)),
        travel(least_travel(AGITATO))
      ]
      # => [17, 1]
    end
    # end: compare_travel

    def hand_stays
      Tab.render(least_travel(AGITATO).map { |place| [place] })
    end

    # segment: count_ways
    def count_ways
      [ways(AGITATO), ways(MOUNTAIN_KING)]
      # => [192, 69_657_034_752]
    end
    # end: count_ways
  end
end
