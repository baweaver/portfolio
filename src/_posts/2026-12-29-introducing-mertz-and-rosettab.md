---
layout: "post"
title: "Introducing Mertz and Rosettab: Guitar Tab from Any Music"
date: "2026-12-29"
categories: []
tags: ["ruby", "music", "open-source", "mertz"]
description: "Mertz is a Ruby gem that turns a score or a recording into guitar tab that you can play. Rosettab is a free library of more than 490 pieces, with a player for each one."
---

I'm a classical guitar player, and I have a problem. So much of the music that I want to play happens to be on the piano, on violin, or on any instrument _other_ than the guitar. Don't get me wrong, I'm certainly a fan of classical guitar music, but what I'd give sometimes to be able to play Rachmaninoff, Grieg, or others on my guitar without having to hand-transpose things over the course of a solid week or two per piece.

Well that of course started a rabbit hole, in which I thought: "Well why _can't_ I?"

What defines musicality? What makes a transcription good? How do we detect voicings, choral elements, instrumentation, phrasing, and what makes something actually feel like a solid piece? Well as it turns out that's a rather involved question that involves a non-trivial amount of academic research papers and theory, so given that I had this lovely little vacation and an AI agent _very_ capable of pulling some of this together it was time to take a swing at that little dream of mine, and this is where we ended up:

<%= render Shared::AudioPlayer.new(file: "introducing-mertz-and-rosettab/italian-polka.mp3", title: "Rachmaninoff's Italian Polka, on one guitar") %>

One of my favorite composers, Rachmaninoff, is certainly not friendly even on the piano. This piece is initially meant for four hands at one piano, and Rachmaninoff himself is known for his massive handspans and penchant for using them as well as all 88 keys of the piano at every opportunity. One can imagine, then, that transposing anything he writes would be an exercise in futility, if not hand-icide for any guitarist.

Well that's just what made it such an excellent test to see whether or not we could get to a reasonable approximation of a transcription deterministically by combining a series of rules, heuristics, scoring mechanisms, and other tools. That's where my new gem Mertz comes in.

[Mertz](https://github.com/baweaver/mertz) is a Ruby gem that turns music into guitar tab. [Rosettab](https://baweaver.github.io/rosettab/) is a free site with more than 490 pieces, where you can hear each one, slow it down and loop the measures that give you trouble. Both are open source, and the research that went into them is credited [at the bottom](#credits).

## What Mertz does

More "proper" classical guitarists read from sheet music, but for folks like me with a bit of a non-standard skill acquisition path, and a love for [classtab.org](https://www.classtab.org) that got us started? We tend to use tablature, or tabs for short. A tab has six lines for the six strings of a guitar, and the numbers on them say which fret to press, rather than which note to play.

Transcribing to one from piano or another instrument tends to be fairly involved, so what if a program could do it, or get most of the way for you? You give Mertz a [MIDI](https://en.wikipedia.org/wiki/MIDI) file, a [MusicXML](https://www.musicxml.com) score or a recording, and it writes the tab as a PDF:

```bash
gem install mertz
mertz traumerei.mid
```

(You'll need Ruby 4.0 or later. Recordings and MP3 files need a bit more, and `mertz setup` gets that for you.)

With `-o -` it prints the tab instead. Here's the first row of Schumann's _Träumerei_, from [the MIDI file at Mutopia](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=504):

<%= render Shared::CodeBlock.new(file: "introducing-mertz-and-rosettab/mertz.txt", segment: "traumerei", lang: "text") %>

When playing a piano you have 88 keys that you can cover using 10 fingers. A guitar? It has six strings and four fingers to fret them with, a thumb if you're avant-garde, and maybe a [lip and nose technique](https://www.youtube.com/watch?v=F88ci6ggp5I) if you're really reaching, but assume four fingers for simplicity here.

Mertz kept <%= claim("notes kept", 263) %> of the <%= claim("notes in the original", 339) %> notes from the piano version here and moved the whole piece down by a half step. It simplifies what the left hand has to do, and tries not to cut the main voice of the song. From that point it needs to decide what fret a given note should be played on, and how that flows with the rest of the song to make sure that my hand isn't flying up and down the neck of the guitar every other measure.

Really a vast majority of what makes Mertz interesting to me is that you can import something to Guitar Pro from a MIDI file easily enough, but simplifying the song and making sure a human hand has a fighting chance at playing what it produces? That turned out to be a much harder problem.

Why the name Mertz? It's named after [Johann Kaspar Mertz](https://en.wikipedia.org/wiki/Johann_Kaspar_Mertz), a guitarist from the 1800s who wrote for the instrument the way that others wrote for the piano. I've been fond of his nocturnes for years, and [28 of his pieces for guitar](https://baweaver.github.io/rosettab/tabs?composer=johann-kaspar-mertz) are on Rosettab, with very nearly every note he wrote.

## What Rosettab does

Great, I have a way to transcribe music, but I need a way to be able to see it and play it too. I wanted something which could play the music, allow me to practice it, organize it, and make it easier to work around. That's where [Rosettab](https://github.com/baweaver/rosettab) comes in.

There's Grieg, Brahms, Rachmaninoff, and Schumann among others. Every piece comes with:

- A player that follows the tab, slows down, and loops any measures you pick
- An estimate of the exam grade, so you can find something at your level
- A note on which techniques it needs, and how to practice them
- Text, MIDI, and MusicXML you can download

Right now it's a static site hosted on GitHub Pages, much like this blog you're reading now. Perhaps in the future, depending on storage needs, it may evolve to offload efforts to a Cloudflare R2 or similar service, but for now this is its home.

## Whose music it is

Depending on how you look at it a piece of tablature has three owners:

1. **The Composer** - Who wrote the music itself?
2. **The Arranger** - Who wrote down this version or interpretation of the music?
3. **The Tabber** - Who converted that into tab format?

I have explicitly ensured that all music used here is public domain in the United States. The scores themselves are a mixture of public domain and Creative Commons from places like [OpenScore](https://github.com/OpenScore/Lieder), [Mutopia](https://www.mutopiaproject.org), [PDMX](https://zenodo.org/records/15571083) and [DCML](https://github.com/DCMLab). These projects would not exist without them, or without the people who typed those scores in and shared them.

Every tab on the site has an explicit license requirement, and will break the build if one is missing. If there ever does happen to be a tab or score that is yours and you'd rather not have it included [email me](https://baweaver.github.io/rosettab/contact) and I will immediately take it down, no questions asked, and can extend it to all music sourced from any of your sites. You don't need a reason, it's your music, and even if the license allows it I want to respect that.

The polka up there is a good example of why that matters. The first score I had of it was marked as free, but nothing said who had arranged it, and it looked an awful lot like a modern concert version. So we threw that one out and started over from [Alexander Siloti's version](https://imslp.org/wiki/Polka_italienne_(Rachmaninoff,_Sergei)) from the early 1900s, typed in from a scan. That's [the tab on Rosettab now](https://baweaver.github.io/rosettab/tabs/rachmaninoff-italian-polka-siloti/).

## What it can't do yet

The problem with any algorithm is that there are many things we can reduce to rules, scores, heuristics, or otherwise but the concept of beauty is not something easily captured by a machine. We can certainly get close, and it saves us a lot of work, but to me at the end of the day a human is required to produce something that we call music.

I had a lot of help from AI agents in making this, especially Claude Opus 5.6, but this is predicated on several older libraries I had been experimenting with around tab viewers, music players, music theory libraries in Ruby, and years and years of playing guitar. It certainly helps me file through mass amounts of information and papers, but the end decision of whether or not that makes something sound good is still up to me, the human, and that's what makes art art.

Note that grades are estimates, notes are best guesses, and scores are given on how much your hands are going to be flying around the fretboard. With this many tabs it will take me a good bit of time to play through all of them and refine things. A lot of these, especially beyond grade 8, are probably not quite human playable yet and require further refinement.

This was built in a period of 3-4 days, but I would rather share early than wait for perfection here, as what I've already built is very interesting on its own.

## Try it

Pick [something at your level](https://baweaver.github.io/rosettab/tabs/) and play it. If a measure makes you wonder who has hands like that, [open an issue](https://github.com/baweaver/mertz/issues) with the name of the piece and the measure. That kind of report is how Mertz learned a good part of what it knows about hands, and I'll certainly be playing through several and refining things myself.

And if there's a piece that you've always wanted on guitar and never found, give Mertz the MIDI file and see what comes out. It even works on YouTube videos, and that one... that one was especially involved.

## What Next?

I have an entire range of articles queued up that I'm working on refining walking through the theory here in more detail, which should be going out over the next few weeks to months. I'll continue to expand the library with OCR to work on more public domain music. If you have something you particularly want to see let me know, but as a general rule I will only host music with clear licenses allowing for sharing.

There was also a mention of turning parts of this into an a cappella generator, but that's another rabbit hole and I need to find the bottom of this one first.

## Credits

Very little of the theory in Mertz started with me. These are the people whose work it leans on the most, and what each of them gave it:

**Harmony**

- **Chords:** Bryan Pardo and William Birmingham, [Algorithms for Chordal Analysis](https://doi.org/10.1162/014892602760137167) (2002)
- **Keys:** Carol Krumhansl and Edward Kessler's [key profiles](https://doi.org/10.1037/0033-295X.89.4.334) (1982)
- **Moving from one chord to the next:** Dmitri Tymoczko, [The Geometry of Musical Chords](https://doi.org/10.1126/science.1126287) (2006)

**Tune and voices**

- **Following a voice from note to note:** David Huron, [Tone and Voice](https://doi.org/10.1525/mp.2001.19.1.1) (2001)
- **Telling the tune from the rest:** Katerina Kosta, Wei Tsung Lu, Gabriele Medeot and Pierre Chanquion, [A Deep Learning Method for Melody Extraction](https://archives.ismir.net/ismir2022/paper/000091.pdf) (2022)
- **Where phrases start:** David Temperley's Grouper, as described by [Marcus Pearce, Daniel Müllensiefen and Geraint Wiggins](https://zenodo.org/records/1417115) (2008)

**Arranging for the guitar**

- **Leaving notes out or moving them by octaves, and adding none:** Gen Hori, Hirokazu Kameoka and Shigeki Sagayama, [Automatic Arrangement for Guitars](https://doi.org/10.2197/ipsjjip.21.264) (2013)
- **Protecting the tune and the bass, and keeping the difficulty in hand:** Eita Nakamura and Kazuyoshi Yoshii, [Statistical Piano Reduction](https://arxiv.org/abs/1808.05006) (2018)
- **Fingering as a search for the best path:** Samir Sayegh, [Fingering for String Instruments](https://doi.org/10.2307/3680014) (1989), who had the idea long before we got to it

**Hearing a recording**

- **Notes:** Spotify's [basic-pitch](https://github.com/spotify/basic-pitch), and for pianos [Transkun](https://github.com/Yujia-Yan/Transkun) by Yujia Yan, Frank Cwitkowitz and Zhiyao Duan
- **Beats:** Daniel Ellis, [Beat Tracking by Dynamic Programming](https://doi.org/10.1080/09298210701653344) (2007)
- **Meter:** Fred Lerdahl and Ray Jackendoff's [Generative Theory of Tonal Music](https://en.wikipedia.org/wiki/Generative_theory_of_tonal_music) (1983), and Kentaro Shibata, Eita Nakamura and Kazuyoshi Yoshii, [Non-Local Musical Statistics](https://arxiv.org/abs/2008.12710) (2021)
- **Barlines:** Nick Whiteley, Taylan Cemgil and Simon Godsill, [Bayesian Modelling of Temporal Structure](https://archives.ismir.net/ismir2006/paper/000044.pdf) (2006)

**Judging the result**

- **What a listener expects to come next:** Marcus Pearce's [IDyOM](https://www.marcus-pearce.com/idyom/) (2005)
- **Structure and repetition:** Shih-Lun Wu and Yi-Hsuan Yang, [The Jazz Transformer on the Front Line](https://arxiv.org/abs/2008.01307) (2020)
- **Motifs that come back:** David Temperley, [Melodic Pattern Repetition and Efficient Encoding](https://doi.org/10.18061/emr.v18i2.9289) (2024)

**Playing it back**

- **The sound of a string:** Kevin Karplus and Alex Strong, [Digital Synthesis of Plucked-String and Drum Timbres](https://doi.org/10.2307/3680062) (1983)
- **Breathing with the phrases:** Anders Friberg, Roberto Bresin and Johan Sundberg's [KTH rules](https://doi.org/10.2478/v10053-008-0052-x) (2006), in Rosettab's player

That's the short version. Mertz's [research notes](https://github.com/baweaver/mertz/blob/main/docs/research.md) have many more, with what we measured for each and what we tried and left out.
