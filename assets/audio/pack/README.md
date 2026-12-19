# Pack opening sounds

Made from scratch by `tools/make_pack_sounds.py` (sine/saw oscillators, plucked strings, filtered
noise; no samples, nothing downloaded). OGG Vorbis, 44.1 kHz, mono. Every file is set to about the
same loudness (loudest 300 ms), rising only 3.5 dB from reveal_1 to legend, so the cues get bigger by
being richer, not just louder. Peaks at or under -1 dBFS, no clipping.
Remake: `python3 tools/make_pack_sounds.py`. Check: `python3 tools/make_pack_sounds.py --check`
(prints levels and writes `pack_sounds_sheet.png`, waveforms and spectrograms).

| File | Key in PackShow.SOUNDS | Length | What it sounds like | When it plays |
|---|---|---|---|---|
| pack_shake.ogg | pack_shake | 1.00 s | foil crinkle getting busier over a soft rumble | the pack rising and shaking (deeper for dearer packs) |
| pack_tear.ogg | pack_tear | 0.80 s | a quick rip, a soft pop, a few sparkles | the strip tearing off (Silver/Gold/Legendary: slower and louder) |
| reveal_1.ogg | reveal_1 | 0.70 s | one soft plucked note and a breath of air | a 1-star duplicate |
| reveal_2.ogg | reveal_2 | 1.00 s | a bright two-note chime going up | a 2-star, or any NEW 1-star |
| reveal_3.ogg | reveal_3 | 1.35 s | a strummed major chord of bells with sparkle | a 3-star |
| reveal_4.ogg | reveal_4 | 1.80 s | a rising five-note arpeggio into a shimmering chord | a 4-star, or any SHINY |
| reveal_5.ogg | reveal_5 | 2.60 s | da-da-DAAA brass fanfare, bells, low boom, cymbal swell | a 5-star or TEAM OF THE WEEK |
| legend.ogg | legend | 2.50 s | drum-roll pickup, big C-F-C fanfare, choir "aah", bells | a LEGEND |
| shiny_sparkle.ogg | shiny_sparkle | 1.20 s | a shower of glittery high tings | on top of a shiny card's own sound |
| drumroll.ogg | drumroll | 1.10 s | a soft snare roll building up | while the last card's back waits, when it's 4-star / shiny or better |

Upload each .ogg in Creator Hub (Audio), then put its `rbxassetid://...` in `PackShow.SOUNDS`
(src/PackShow.lua). An empty id = that sound stays silent.
