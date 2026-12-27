# Match sounds

Made from scratch by `tools/make_match_sounds.py` (sine/saw oscillators, formant-filtered "voices",
filtered noise; no samples, nothing downloaded). OGG Vorbis, 44.1 kHz, mono. Each file is set to a
target loudness (loudest 300 ms, `LEVEL_DB` in the script): the crowd bed well under everything, the
whistles a little under the crowd cues, the wee screen sounds (choice, coin) under those. Peaks at or
under -1 dBFS, no clipping. `crowd_loop.ogg` is built round (filtered in the frequency domain, swells
whose periods divide 8 s), so its end runs straight into its start: it loops with no click.
Remake: `python3 tools/make_match_sounds.py`. Check: `python3 tools/make_match_sounds.py --check`
(prints levels, lengths and the loop seam, and writes `match_sounds_sheet.png`).

| File | Key in MatchSounds.SOUNDS | Length | What it sounds like | When it plays |
|---|---|---|---|---|
| crowd_loop.ogg | crowd_loop | 8.00 s (loops) | a murmuring crowd with slow swells and a soft far-off "oh-oh-oh" chant | under the whole match: quieter on the flat view, louder in 3D; fades at full time |
| crowd_cheer.ogg | crowd_cheer | 3.60 s | the roar going up, whoops, then clapping | your goal (full); their goal (the away end, 35%, under the groan); a win at full time |
| crowd_ooh.ogg | crowd_ooh | 1.50 s | "ooooh!" rising and falling away | a save or a miss (either side; not on FAST) |
| crowd_groan.ogg | crowd_groan | 1.50 s | "awwww" sliding down | they score |
| crowd_applause.ogg | crowd_applause | 2.60 s | warm applause swelling in and pattering out | full time, with the Man of the Match panel |
| whistle_short.ogg | whistle_short | 0.60 s | one quick peep | a booking |
| whistle_kickoff.ogg | whistle_kickoff | 1.20 s | one long blast | kick off, both halves |
| whistle_half.ogg | whistle_half | 1.50 s | two blasts | half time |
| whistle_full.ogg | whistle_full | 1.95 s | three blasts, the last one long | full time |
| kick.ogg | kick | 0.40 s | a round thud with a leathery slap | 3D view: every shot struck (your shot and save too) |
| net.ogg | net | 0.90 s | a soft thud and a swish of netting | 3D view: the ball hits the net |
| post.ogg | post | 0.60 s | a dull hollow "dunk" (27 Dec; the old one went "ping") | off the post (flat: with the ooh; 3D: as the ball hits it) |
| card.ogg | card | 0.75 s | a cheeky "dun-DUN" brass stab | the yellow/red card pop-up (just after the whistle) |
| choice.ogg | choice | 0.35 s | a soft round pop with a sparkle | a quick-choice card appears |
| coin.ogg | coin | 1.30 s | a flick "ting", then clink-clink-rattle as it lands (0.85 s in) | the coin toss (timed so the landing matches the coin) |

Upload each .ogg in Creator Hub (Audio), then put its `rbxassetid://...` in `MatchSounds.SOUNDS`
(src/MatchSounds.lua). An empty id = that sound stays silent; the rest still play.
