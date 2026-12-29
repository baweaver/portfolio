---
layout: "post"
title: "Introducing Mertz and Rosettab: Guitar Tab from Any Music"
date: "2026-12-29"
categories: []
tags: ["ruby", "music", "open-source", "mertz"]
description: "Mertz is a Ruby gem that turns a score or a recording into guitar tab that you can play. Rosettab is a free library of more than 490 pieces that it arranged, with a player for each one."
---

<%= render Shared::AudioPlayer.new(file: "introducing-mertz-and-rosettab/italian-polka.mp3", title: "Rachmaninoff's Italian Polka, on one guitar") %>

Rachmaninoff wrote that polka for two people at one piano, and what you're hearing is a single guitar. Getting music I love from the one to the other is what the two projects I'm sharing today are for.

[Mertz](https://github.com/baweaver/mertz) is a Ruby gem that turns music into guitar tab. [Rosettab](https://baweaver.github.io/rosettab/) is a free site with more than 490 pieces that it arranged, where you can hear each one, slow it down and loop the measures that give you trouble. Both are open source.

## What Mertz does

If you haven't run into tab before, it's six lines for the six strings of a guitar, and the numbers on them say which fret to press. It's a wonderful way to learn a piece, provided that somebody wrote one for the piece you love. For a lot of piano music and songs from the 1800s nobody did.

You give Mertz a [MIDI](https://en.wikipedia.org/wiki/MIDI) file, a [MusicXML](https://www.musicxml.com) score or a recording, and it writes the tab as a PDF:

```bash
gem install mertz
mertz traumerei.mid
```

(Recordings and MP3 files need a bit more, and `mertz setup` gets that for you.)

With `-o -` it prints the tab instead. This is the beginning of Schumann's _Träumerei_, from [the MIDI file at Mutopia](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=504):

<%= render Shared::CodeBlock.new(file: "introducing-mertz-and-rosettab/mertz.txt", segment: "traumerei", lang: "text") %>

(I've cut the rows after the first one.)

A piano has 88 keys and ten fingers on them. A guitar has six strings and four fingers to press them with, so most piano music doesn't fit as it's written. Mertz kept <%= claim("notes kept", 263) %> of the <%= claim("notes in the original", 339) %> notes here and moved the whole piece down by a half step. It drops notes and moves them by octaves until a hand can hold what's left, and it never adds one of its own. The tune is the last thing to go.

After that it chooses a string, a fret and a finger for every note. Most notes can be played in several places, and the good place depends on where your hand is coming from and where it has to be next.

It's named after [Johann Kaspar Mertz](https://en.wikipedia.org/wiki/Johann_Kaspar_Mertz), a guitarist from the 1800s who wrote for the instrument the way that others wrote for the piano. I've been fond of his nocturnes for years, and [28 of his pieces for guitar](https://baweaver.github.io/rosettab/tabs?composer=johann-kaspar-mertz) are on Rosettab, with very nearly every note he wrote.

## What Rosettab does

Rosettab is where those tabs live. There's Grieg, Brahms, Rachmaninoff, Clara Schumann and a good few Christmas carols, and every piece comes with:

- A player that follows the tab, slows down, and loops any measures you pick
- An estimate of the exam grade, so you can find something at your level
- A note on which techniques it needs, and how to practice them
- Text, MIDI and MusicXML to take with you

It's a static site on GitHub Pages. There's no account, nothing is for sale, and it doesn't track you.

## Whose music it is

A tab has three owners. The composer wrote the music, somebody typed the score into a computer, and somebody arranged it. All of the music on Rosettab is in the public domain in the United States. The scores were typed by people who gave them away or put them under a Creative Commons license, at [OpenScore](https://github.com/OpenScore/Lieder), [Mutopia](https://www.mutopiaproject.org), [PDMX](https://zenodo.org/records/15571083) and [DCML](https://github.com/DCMLab) for the most part. Neither project would exist without them.

Every tab names those people, and the build stops if a name or a license is missing. If one of the scores is yours and you'd rather not have it there, tell me and it comes down. You don't need a reason.

The polka up there is a good example of why that matters. The first score I had of it was marked as free, but nothing said who had arranged it, and it looked an awful lot like a modern concert version. So we threw that one out and started over from [Alexander Siloti's version](https://imslp.org/wiki/Polka_italienne_(Rachmaninoff,_Sergei)) from the early 1900s, typed in from a scan. That's [the tab on Rosettab now](https://baweaver.github.io/rosettab/tabs/rachmaninoff-italian-polka-siloti/).

## What it can't do yet

Mertz knows a lot about hands and very little about beauty. It can tell you that a jump is too far for the time you have, and it has no idea whether the result is worth hearing. The grades are estimates, and I haven't played most of them myself. Some of them are still too hard, and some sit lower and darker than they should.

I also had a good deal of help. AI agents did much of the coding, the measuring and the reviewing with me, and I'm the one who listens and says what's wrong with it.

## Try it

Pick [something at your level](https://baweaver.github.io/rosettab/tabs/) and play it. If a measure makes you wonder who has hands like that, [open an issue](https://github.com/baweaver/mertz/issues) with the name of the piece and the measure. That kind of report is how Mertz learned a good part of what it knows about hands.

And if there's a piece that you've always wanted on guitar and never found, give Mertz the MIDI file and see what comes out.
