---
layout: "post"
title: "Arranging for Guitar in Ruby: Choosing a Key and Tuning"
date: "2027-01-01"
categories: []
tags: ["ruby", "music", "algorithms", "arranging-for-guitar"]
series: "arranging-for-guitar"
description: "Every note has several places on a guitar, and Rachmaninoff's bells are too low for all of them. This post builds from a fret lookup to a search over 24 keys and tunings, in plain Ruby."
---

I still remember hearing it for the first time, Rachmaninoff's prelude in C# minor. It was one of the songs that convinced me, however poorly, to attempt to play piano. The opening is unmistakable, three bells ringing low enough to rattle your headphones, and it's no wonder it's also called the "Bells of Moscow". If you haven't heard it before, here's [Rousseau playing it on the piano](https://www.youtube.com/watch?v=sCtixpIWBto), and here's [Rachmaninoff himself in 1919](https://commons.wikimedia.org/wiki/File:Sergei_Rachmaninoff_performs_Rachmaninoff%27s_Prelude_in_C_sharp_minor,_Op._3.ogg).

A question I've had for the longest time was whether or not such a piece could even be attempted on the guitar. As mentioned in <%= post_link "the intro", slug: "introducing-mertz-and-rosettab" %>, Rachmaninoff has a penchant for using _all_ of the piano, especially on the bass end, so compressing it into a guitar tune is quite a feat. Here's an attempt at the opening distilled automatically by Mertz, my library for transcribing music for guitar:

<%= render Shared::AudioPlayer.new(file: "arranging-for-guitar/opening.mp3", title: "Rachmaninoff's Prelude in C sharp minor, the opening, on one guitar") %>

> **Note**: The recordings in this post are played on a real nylon string guitar, note by note, using the [Musical Instrument Samples](https://theremin.music.uiowa.edu/MISguitar.html) from the University of Iowa Electronic Music Studios. Thank you to Lawrence Fritts, who created the collection, and to Brian Penkrot, who played the guitar for it.

Before Mertz, I had a folder of random guitar tabs that I was getting tired of organizing. What started as cleanup ended up becoming the basis for Mertz and Rosettab, and this article series is about how I got there.

![A strip of film with six pictures from later parts: a bell breaking down a door, an iron that flattens wavy lines, a swan next to one that has nine dots left, a finger coming down on a string like a hammer, a finished jigsaw of a singing bird, and two fingers sharing the work on a guitar neck.](/images/posts/arranging-for-guitar/01/coming-up.svg)

By the end there's a library of more than a thousand guitar pieces, all public domain or Creative Commons with attribution, that are automatically generated and fully repeatable.

We'll start in this post by exploring how we can make those three bells of the prelude ring in a way which is believable on the guitar. You don't need to read music for these posts, and you won't need a guitar either. As much as possible I will be explaining what we need when we need it, and proving it through code examples.

## The locked tab

Now in that old disorganized folder I had one particular tab, a sheet that tells you where to put your fingers, that was locked behind a password. I did have the password, but I kept on losing track of the email that it was in, so I sent an agent after making an unlocked version so I didn't have to do that anymore.

As these things go, once you open the box you can't help but notice all of the other things that need cleaning up in there as well, and so begins the rabbit hole.

There were a substantial number of MIDI files in there (that's music written down for a computer), many of which I'd love to play. When importing them into something like Guitar Pro, though, the auto-transcription makes pieces which are quite frankly unplayable as-is with wild stretches, hands flying everywhere on the neck, notes above playable frets, and more.

If I wanted to play them I needed something better that could identify two things:

1. **Playability** - Can a human stand even a reasonable chance of playing this piece as-is? How difficult is it?
2. **Musicality** - Even if we have a playable piece, did we sacrifice its musicality to get there? Actually, how do we even define musicality and what is pleasant to play?

The former is unsurprisingly easier than the latter.

![A machine named Mertz takes in the notes of a piano piece through a funnel and sends a page of tab out on a conveyor belt. Something playable, it says under it, with a question mark.](/images/posts/arranging-for-guitar/01/the-question.svg)

A lot of this was done within a few days over Christmas break in December 2026, with AI agents doing a good portion of the coding based on a lot of my previous musical work in Ruby. What came out of it is [a gem](https://github.com/baweaver/mertz) named Mertz, after [Johann Kaspar Mertz](https://en.wikipedia.org/wiki/Johann_Kaspar_Mertz), whose nocturnes I've been fond of for years. The code in these posts is a smaller version of what's in there, and all of it has tests next to it in <%= repo_link "the folder for this post", "src/_code/arranging-for-guitar-choosing-a-key-and-tuning" %>.

## Notes as numbers

When learning notes piano is perhaps the easiest instrument to see things on, as every key plays one note, and the difference between each key and its closest neighbor, black or white, is a _half step_.

For a [MIDI](https://en.wikipedia.org/wiki/MIDI) file every one of those notes corresponds to a number, such that middle C on a piano is 60, the next is 61, and so on. That means the difference between two notes can be found with subtraction.

Now if I were learning music I wouldn't want to hear those numbers, I'd want something a bit easier to understand. For music those are the letters A through G, and each white key corresponds to one of those letters in order. The black keys correspond to half steps which can be seen either as a sharp (`#`) for a half step higher or a flat (`b`) for a half step lower. Each black key can go by either name, and we'll stick with sharps here. That gives us twelve names to work from, starting at C:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar/music.rb", segment: "pitch") %>

Using `divmod` on the number gives us both halves of the name: how many full cycles of twelve we've been through, which is the octave, and how far into the current one we are, which is the letter. (The `- 1` is there because the C that MIDI calls 0 is so low that its octave is number -1.)

Once we've used all 12 we start the cycle again, and the octave number goes up with every C, not every A. That means an A1 is nine steps higher than a C1. When we see C2, C3, C4, and C5 they're each twelve apart:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/basics.rb", segment: "every_c", unwrap: true) %>

That distance of twelve is called an _octave_. It may seem odd to give two different notes the same name, and the reason is in how they sound.

A note is produced by sound vibrations, and the faster the vibration the higher the note. An A above middle C, for instance, vibrates, or swings back and forth, 440 times a second. We can derive the frequency of other notes like so:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/basics.rb", segment: "swings") %>

This is done so that every 12 steps doubles the frequency. A single step is about 1.06x as fast, and doing that 12 times gets you the double. Try it on three A's:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/basics.rb", segment: "every_a", unwrap: true) %>

When one string swings exactly twice as fast as another they line up so well that our ears hear them as the same note, just higher. You've likely heard this at a birthday party, where the adults and the kids are all singing the same song but the kids are an octave or so above. That means we can move a note by an octave and it will hardly change, which is going to be very useful for those bells.

To hear that for yourself here are A2, A3, and A4 one after another, and then all three together. See if you can still pick out three separate notes in that last one:

<%= render Shared::AudioPlayer.new(file: "arranging-for-guitar/three-as.mp3", title: "An A in three octaves, one after another and then together") %>

## Strings and frets

The problem starts when you realize that a guitar is much less straightforward than the piano. A piano has exactly one key for each of its 88 notes, but a guitar has six strings and a lot of shared notes on those strings.

If you pluck a string without pressing it down anywhere you'll get the note it was tuned to, which is called playing an _open_ string. As you press it down behind the frets (those metal bars across the neck) the part of the string that vibrates gets shorter, producing higher notes, and each fret is a half step higher than the last. The strings are counted 1 to 6 starting from the thinnest and highest-sounding string, the one closest to the floor, so for the second string if we were to walk it up the frets we could see this:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/basics.rb", segment: "up_a_string", unwrap: true) %>

That's the open string, and then five frets. The last one is an E4, and the first string is _tuned_ to E4. The same note is in two places, and this happens a lot on guitar. So for any note we'll want to know all of the places where you could play it:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar/music.rb", segment: "guitar") %>

A guitar is normally tuned to `EADGBE` from lowest to highest, which we have in `STANDARD` the other way around, since string 1 is the highest. Given that we can use `places` to figure out everywhere we could play a given note, which goes back to subtraction: it subtracts each open string from the note we want, and what's left is the fret. We also want to reject any position which is outside of our frets' range, since we can't really play above or below them, and most classical guitars stop at fret 19. That same E would need fret 24 on the sixth string, for instance, so that one is out. (Yes, technically you can go higher, but remember basics for now.)

Try it on that same E:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/fingering.rb", segment: "five_places", unwrap: true) %>

![A piano keyboard with one E lit up. Dotted lines run from it to a guitar neck, where the same E turns up five times: on the open first string, and at frets 5, 9, 14 and 19 of the next four.](/images/posts/arranging-for-guitar/01/five-places.svg)

We can get the same E in five different places, which is a level of complexity not present on a piano. That means sheet music for guitar leaves some interpretation to you, as it shows which note to play but not where. Ideally you want to make sure your hand is moving as _little_ as possible, which can be a bit of a fun problem contextually when you include more than a few notes.

## Reading a tab

You can see why some guitarists like tabs, as they tell you exactly where to place your fingers, with a line for each string going from the highest-sounding to the lowest. That means the string closest to the floor is the one on top. The numbers on a line tell you which fret to press, and a zero is an open string. You read it from left to right, and numbers in the same column are played together.

If we were to print one out we'd start with a list of moments, where each moment has every place that's played at once:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar/music.rb", segment: "tab") %>

Consider this light example of three moments to start with:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/basics.rb", segment: "first_tab", unwrap: true) %>

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/output.txt", segment: "first_tab", lang: "text") %>

For the first moment you place a finger down on the first fret of the second string and pluck it, the second plucks the highest string open, and the third places fingers down on the third fret of both the first and fifth strings and plucks them together.

What a tab like this doesn't tell you is which fingers to use, and in classical guitar that matters for both hands. The right hand plucks the strings with the thumb and separate fingers rather than a pick, and sometimes strums with the thumb. The left hand presses the strings down with four fingers, as the thumb is behind the neck, and starting from the index finger they cover about four frets, one for each. A good position keeps fingers close and minimizes movement, while a bad one sends your hands darting up and down the neck and tripping all over each other.

## Starting with the lowest fret

When you're getting started your left hand tends to stay very close to the top of the neck, near the tuning pegs, which is called first position. In fact you'll notice a lot of songs tend to group notes here as they're generally easier to play, and an open string can carry more resonance when left to ring. That makes our first rule an easy one: always take the lowest fret. `choices` below gets us every place for each note, or errors if there isn't one, and `lowest_fret` picks from those:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/fingering.rb", segment: "lowest_fret") %>

Early in the process we need something to measure against, almost as a standard of what "good" looks like, and try and calibrate ourselves against that. For a simple heuristic we can see how often we happen to pick the same places as another transcription:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/fingering.rb", segment: "agreement") %>

To do this we're going to need a tune, and [In the Hall of the Mountain King](https://en.wikipedia.org/wiki/In_the_Hall_of_the_Mountain_King) is a good place to start. Edvard Grieg wrote it in 1875 for a scene in Ibsen's play _Peer Gynt_. It starts out slowly, quietly, almost sneaking in to a forbidden place. As it continues the speed increases, the fervor with it, faster and louder until it feels like everyone is running in every direction. Let's take a look at that first section to start:

<%= render Shared::AudioPlayer.new(file: "arranging-for-guitar/mountain-king-in-a-minor.mp3", title: "The first four measures of In the Hall of the Mountain King, only the tune") %>

> **Note**: The notes are from [a piano score in PDMX](https://zenodo.org/records/15571083), a collection of public domain sheet music.

Our first problem is that Grieg's version starts on a B1, which is lower than our guitar can go, so we need to move everything up. Ten half steps gets us to an A2, which is an open string. This only works if every other note also moves up by the same amount, giving us something which looks like this:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/fingering.rb", segment: "in_the_hall") %>

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/output.txt", segment: "in_the_hall", lang: "text") %>

You can see the quiet start as it slowly climbs and retreats, and that the hand stays very close to the top of the neck the entire time. If we compare that to the way a normal person would play it:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/fingering.rb", segment: "score_the_brick", unwrap: true) %>

A perfect score, though by habit I am always skeptical of 100% whenever I see it. An early version of this learned from 36 pieces by Mertz that people had already written tabs for, and on pieces it hadn't seen before it matched them on 96.5% of the notes. Then I went to look at one of his Romanzes, and an entire measure (a few beats of music) that used to sit under one hand was on a single string.

![A podium with two winners at nearly the same height. Mertz, which studied 36 pieces, stands on 96.5%. Beside it a brick, which always takes the lowest fret, sits on 95%.](/images/posts/arranging-for-guitar/01/the-brick.svg)

Even with all of that work it was only 1.5 points better than always picking the lowest possible fret, as most of those pieces stay near the top of the neck anyways. Our tune does too, so we're going to need something else to show how this breaks. After the introduction to Rachmaninoff's prelude it speeds up with a part marked _Agitato_, or agitated, which is mostly broken chords. A _chord_ is a few notes that are played together, and a broken one plays them one after another instead. These are four notes in a row from the right hand of the pianist (the highest one, where there are several at once):

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/fingering.rb", segment: "brick_goes_up") %>

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/output.txt", segment: "brick_goes_up", lang: "text") %>

Sure, they're correct, but that's not something I would want to play as-is.

## Measuring how far the hand goes

When playing guitar your hand covers about four frets, one for each finger, and you can reasonably stretch to five. That gets easier further up the neck, as the frets are widest near the tuning pegs and get narrower from there. The goal is not necessarily stretch, but the ergonomics of being able to reposition quickly and make that into muscle memory.

Looking back at that top line our hand could reasonably cover 2 to 5 without moving, but getting to 10 requires it to move up the neck, and potentially quickly. Right after that we have to immediately rebound to fret 1. The problem with our `agreement` from before is that it's counting a single note at a time, when the movements between them are just as significant. Given that, what if we tried to measure those instead?

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/fingering.rb", segment: "travel") %>

We can omit open strings, as we don't have to use a finger to press them, and our hand can be anywhere else while it rings.

Given the travel distances we can find the least possible distance we need to move. `Array#product` can give us every combination, and `min_by` picks the one where the hand moves the least. This isn't the efficient way to do it, but it's the easiest one to follow, and we'll build a much faster one later in this series:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/fingering.rb", segment: "least_travel") %>

Given those four notes the hand goes this far, with the lowest fret and least travel respectively:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/fingering.rb", segment: "compare_travel", unwrap: true) %>

That reduces seventeen frets of travel down to one. The first note ends up at the eleventh fret a few strings down, and the others are next to it on the tenth fret, each of those three on a string of its own. One finger can lie flat across all three of those, the next finger takes the eleventh fret, and the hand stays where it is. (`travel` still counts the one fret between them, since it only looks at the frets and doesn't know that you have four fingers.)

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/output.txt", segment: "hand_stays", lang: "text") %>

![Two guitar necks. On the first, a hand moves along a single string from fret 2 to 5, leaps to 10, and leaps all the way back to 1. On the second the same four notes sit on three strings at frets 10 and 11, all under one hand.](/images/posts/arranging-for-guitar/01/one-string.svg)

It tries every combination there is, and that gets out of hand quickly:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/fingering.rb", segment: "count_ways") %>

If your danger radar is going off, congrats, because that's 192 for our four notes, and <%= claim("ways to play the Mountain King", "70 billion") %> for the twenty-six in the Mountain King. For a whole tune we'd need something smarter, and we'll get to that later in the series. For a handful of notes it'll do nicely, and it'll also do for a chord.

## Rachmaninoff's three bells

Rachmaninoff's [Prelude in C sharp minor](https://en.wikipedia.org/wiki/Prelude_in_C-sharp_minor_(Rachmaninoff)) opens with three low bells, which are the first thing you heard at the top of this post. They're an A, a G sharp, and a C sharp, each one lower than the last, and they form the backbone of everything else in this opening.

> **Note**: The notes are from [the sheet music](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=2033) in Petro Kostandy's edition, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).

Remember that the pianist gets two hands and a lot more notes to hit, while a guitarist is going to have to be a good deal more creative to compress that down:

![A piano keyboard with a hand at each end. Below it a guitar neck, where one hand has to get from the left end to the right end half a beat later.](/images/posts/arranging-for-guitar/01/one-hand.svg)

You cannot translate a piece this hard as-is, it would be completely unplayable. Mertz grades how hard pieces are for this exact reason, as a check, and it ranges from 1 for beginners to 10 for extremely seasoned professionals called virtuosos. As written the prelude is already at an 8 with 17% of its notes well outside of the reach for a guitar. Some of those have to go, but we have to preserve the core essence of the song, the bells themselves. Each bell is several notes at once, and these are the lowest ones from each:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/bells.rb", segment: "written") %>

The lowest note on a guitar is its lowest string played open, an E2. Given that the highest of the three bells, an A1, is already below that we have a problem that we need to address.

## Step one: raise what's too low

As we saw earlier, moving a note by an octave hardly changes it. That means we can take each bell and keep moving it up by an octave until the guitar can reach it:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/bells.rb", segment: "raise_each") %>

On a guitar in its usual tuning they end up here:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/bells.rb", segment: "raise_each_result", unwrap: true) %>

The names look right, but if we listen to it something feels off:

<%= render Shared::AudioPlayer.new(file: "arranging-for-guitar/bells-in-c-sharp-minor.mp3", title: "The three bells in Rachmaninoff's key") %>

The first two notes go down like they should, but the last one goes _up_. The mood and core of this piece is the bells driving downwards, so we certainly can't have it jumping back up and sounding questioning rather than resolute.

Let's take a look at the numbers: The lowest string is a 40. The A goes from 33 to 45 with one octave, and the G sharp from 32 to 44, so both of those fit. The C sharp starts at 25, and one octave only gets it to 37, which is still too low. It has to go up a second time and lands at 49, above both of the others, creating this issue.

![A line marks the guitar's lowest string. Rachmaninoff's three bells hang below it, each lower than the last. A and G sharp go up one octave and land above the line. C sharp is still too low after one octave, goes up a second one, and ends up the highest of the three, with a question mark.](/images/posts/arranging-for-guitar/01/basement.svg)

This becomes one of the core complexities of Mertz: A single note versus a contextual phrase of notes. While an octave _does_ hardly change a _single_ note it can dramatically change the color of a phrase, which depends on its shape, or whether it goes up or down from note to note, so we need to be wary. We can write that shape down as a test to catch this. `each_cons(2)` gives us every note with the one that follows it:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/bells.rb", segment: "falls") %>

Rachmaninoff's bells pass, and ours don't:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/bells.rb", segment: "falls_result", unwrap: true) %>

## Step two: move the piece and the guitar

When notes move on their own, phrases break, but if we move them all by the same amount the distance stays consistent:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/bells.rb", segment: "raise_all") %>

The lowest one needs two octaves, so that's what the other two get:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/bells.rb", segment: "raise_all_result", unwrap: true) %>

Great, the bells are falling again, but now we're two octaves above the original smack in the middle of the guitar neck. That means that the resolute deep ringing starts to sound more like wind chimes, and we can't have that. We need them to be both low _and_ falling, and given our current techniques we're not able to pull that off.

What if we started to shift the entire piece by a few steps instead? It's how we got the Mountain King from earlier onto the guitar. Here are the distances between its first seven notes where Grieg wrote them, and then where we put them:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/basics.rb", segment: "gaps") %>

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/basics.rb", segment: "same_tune", unwrap: true) %>

Different notes, but the same distances, and the distances are what makes it the same tune. What does change is the note a piece feels like it rests on, its home, which is what we call the _key_. Grieg's version is at home on B, and ours is at home on A. There are twelve notes to call home, so there are twelve keys to pick from. The prelude is in C sharp minor, and if we move everything up by a half step it's in D minor, which sounds every bit as gloomy.

> **Note**: Yes, there is [endless debate on the color and special meaning](https://www.classical-music.com/features/musical-terms/musical-keys-explained) of certain key signatures, but transcription and compression always come with compromises.

Now the guitar is not _entirely_ immobile, and in fact when transcribing one of the first options we have is lowering the lowest string two half steps from E down to D, giving us a lot more room to work with, which guitarists call [drop D](https://en.wikipedia.org/wiki/Drop_D_tuning).

Twelve keys and two tunings make <%= claim("keys and tunings", 24) %> combinations, so we can write a loop to try every one of them:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/bells.rb", segment: "homes") %>

Six half steps down and five up cover all twelve keys. `raise_each` from step one gets each bell as low as it can go, and `falls?` will tell us where that breaks the shape. `open` counts how many of the bells land on open strings, which matters because an open string can keep ringing while your hand is already on its way to the next chord:

![A guitar whose lowest string is still swinging, marked "still ringing". On the right the hand has let go of the neck and is already off to somewhere else.](/images/posts/arranging-for-guitar/01/open-string.svg)

Given that, we keep the ones where the bells still fall, and put the ones with the most open strings first:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/bells.rb", segment: "falling_homes") %>

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/output.txt", segment: "falling_homes_result", lang: "text") %>

Each line has how many half steps the piece moves, the tuning, where the three bells end up, and how many of them are on open strings. They fall in <%= claim("homes that fall", 8) %> of the 24, and only one of those has two open strings:

![Two rows of twelve small boxes, one row for each tuning and one box for each key, with three little bells in each. In eight of the 24 the bells fall. In only one of them, a half step up with the low string at D, are two of the bells on open strings.](/images/posts/arranging-for-guitar/01/twenty-four.svg)

Handily enough the one we find is a half step up with the lowest string at D. The last bell goes from 25 to 26, meaning its octave is a 38 which is exactly our lowest string. That means we can raise all three bells by just one octave, maintain their distances, and land the lowest note of the prelude on the lowest note of the guitar all in one shot:

![Three big bells hang from a beam, A sharp, A and D, each lower than the one before. The last hangs far below the others, right on the lowest string, which is swinging.](/images/posts/arranging-for-guitar/01/down-to-the-d.svg)

<%= render Shared::AudioPlayer.new(file: "arranging-for-guitar/bells-in-d-minor.mp3", title: "The three bells in D minor, with the lowest string at D") %>

As it turns out someone else got here first. [Francisco Tárrega](https://en.wikipedia.org/wiki/Francisco_T%C3%A1rrega) arranged the first movement of Beethoven's [Moonlight Sonata](https://en.wikipedia.org/wiki/Piano_Sonata_No._14_(Beethoven)), another piece in C sharp minor, around 1885, and [his version](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=2074) makes the exact same move.

## Making the bells louder

But it's just not _more_ enough, if we're playing Rachmaninoff something has to _rattle_ for it to feel real, and he certainly had a technique for doing so. We can echo a note at octaves above it, so while it sounds like one note, it gives a bit more body. Rachmaninoff himself used three octaves, so we'll try and do the same:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/grips.rb", segment: "octaves") %>

Three notes at a time have to fit under one hand, and `product` comes in handy again here. A string can only play one note at a time, so two notes on the same string are out, and so is anything wider than the four frets under your hand:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/grips.rb", segment: "grips") %>

That usually leaves a few. We take the one with the fewest fingers, and the lowest frets if there's a tie. If one hand can't hold it at all we raise an error:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/grips.rb", segment: "easiest") %>

Then we ask for all three bells, with the lowest string at D:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/grips.rb", segment: "three_big_bells") %>

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/output.txt", segment: "three_big_bells", lang: "text") %>

That means that every column represents one bell with all three of its notes. It's certainly more of a stretch, but sometimes rules are meant to be broken for dramatic effect especially in core parts of a song. Accepting some more difficulty for richer peaks, to me, is always worth consideration here.

Here are the bells with a single note each, and then again in all three octaves:

<%= render Shared::AudioPlayer.new(file: "arranging-for-guitar/louder-bells.mp3", title: "The three bells in D minor, one note at a time and then in three octaves") %>

![On the left a tiny bell says bong in front of a closed door. On the right the same note in three octaves is a huge bell bursting through the door, with splinters flying: BONG.](/images/posts/arranging-for-guitar/01/bong.svg)

## What the new key costs

Nothing in transposition is free, this included. Near the end of the piece the opening comes back at full volume on a climb to a high B6. Even moved down an octave that's a B5, and in our key it's a half step higher up to a C6. That gives us some limited options for playing it, if any:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/grips.rb", segment: "off_the_end", unwrap: true) %>

![The end of a guitar neck as a cliff. The highest note in C sharp minor is over the last fret, 19. The same note in D minor is past the edge, over nothing.](/images/posts/arranging-for-guitar/01/off-the-end.svg)

The B is at the very last fret of the highest string, and the C would be one past the end of the neck. When the tune runs out of frets we have it drop down into some very wide, very low chords instead. It still sounds enormous, but if you know this piece well you'll notice.

## The whole prelude in Mertz

Now this was only an introduction to some of the theory behind Mertz, and for people with a musical background perhaps a bit too much on the review side. Mertz itself does this for a whole piece, and a lot more than just that. You can try it yourself:

```bash
gem install mertz
```

Give it a MIDI file, such as [the one from Mutopia](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=2033), and it writes a PDF with the tab in it. With `-o -` it prints the tab instead:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/mertz.txt", segment: "the_whole_prelude", lang: "text") %>

(I've cut this down to the beginning of the piece. The `p` line at the bottom says which fret the hand is at, whenever it moves.)

In this article we've only considered a few tradeoffs. Mertz has to weigh the whole piece, not only this one section, and it ended up landing on three half-steps up in standard tuning, of an E minor key. The bells still fall, and the last is left open for resonance. It also has to make a lot of cuts to make sure human hands stand a fighting chance of playing it, so out of 1,719 notes this has 499. With `--difficulty full` it writes everything that fits on the strings:

<%= render Shared::CodeBlock.new(file: "arranging-for-guitar-choosing-a-key-and-tuning/mertz.txt", segment: "everything_that_fits", lang: "text") %>

That's a half step up with the lowest string at D, our winner out of the 24, and it opens with the same 6, 8 and 8 that we found for the first bell.

If you want the bells as low and as big as they can be, take the full version. It has nearly twice as many notes, and Mertz adds a warning to it that the left hand will need a rest in measures 38 to 41. If you want to get through the whole piece, start with the first one. It's a 3 out of 10 where the full one is a 5, and you don't have to retune for it.

## Further reading

- [`Mertz::Arranging::Piano::PlanDraft`](https://github.com/baweaver/mertz/blob/main/lib/mertz/arranging/piano/plan_draft.rb) and [`Mertz::Arranging::Solo::Reducer`](https://github.com/baweaver/mertz/blob/main/lib/mertz/arranging/solo/reducer.rb) are how Mertz chooses a key and a tuning for a whole piece.
- [`Mertz::Guitar::Solver`](https://github.com/baweaver/mertz/blob/main/lib/mertz/guitar/solver.rb) chooses the places for a whole piece without trying every combination.
- [Hori, Kameoka and Sagayama: Input-Output HMM Applied to Automatic Arrangement for Guitars](https://doi.org/10.2197/ipsjjip.21.264) (2013) is where Mertz gets the rule that a note may be left out or change its octave, and nothing else.
- [University of Iowa Musical Instrument Samples](https://theremin.music.uiowa.edu/MIS.html), created by Lawrence Fritts, is where the guitar in the recordings comes from. Brian Penkrot played every note of a Raimundo 118 for it, and the samples are free to use for any project.

## Wrapping up

Now that was a lot of work for three notes, but the prelude isn't the prelude without them. We ended up moving the entire piece up a half step, lowering a string, and stacking octaves on each bell until they had some weight to them again.

That was also the slow part. About a minute in the piece takes off at over nine notes a second, and somewhere in there is a melody we need to hold on to:

![Night, and a snowstorm made of the notes of the prelude's fast part, all of them alike. It's ten seconds of Rachmaninoff.](/images/posts/arranging-for-guitar/01/snowstorm.svg)

Next time we'll take a look at how to find it.
