# Grand Finale art package for the v66 celebration system

**Capstone only.** The released-source branch already has all 36 ordinary moves
and their image IDs. Don't re-import them from draft #19. This package carries
just the approved player-centred reward: a spinning jump, spark-ring landing
and upward fist pump. Earlier stadium-scale drafts are deliberately excluded.

## Files

- `grand-finale.png` / `grand-finale-locked.png`: upload once, then record the
  real Roblox image IDs. IDs are blank here because no upload was performed.
- `matchday-pose-data.json`: 10 poses with the live player's `t` timing key plus
  the corresponding effect cues. This is art data, not a drop-in Studio patch.
- `reward-and-effect.json`, `grand-finale-pose-reference.png`, and `fx/`:
  approved art, private test outline and eight existing particle textures.
  The JPEG is an offline visual reference, not a live screenshot.

## Two things to preserve when wiring

1. **Keep the reward out of the ordinary reward path.** The existing
   [payout and shop selection](https://github.com/markmarley82-cpu/Football-sticker-game/blob/7314cb54a0d315a9d4a8e86afb3701150005428e/src/StickerServer.lua#L543-L580)
   loop over MOVES. Do not append the capstone to that list. Check all 36
   distinct regular keys in the persisted ownership map, not the purchased
   count or tester display override. Treat the capstone as a separate result
   on load (including an existing complete collection) and after a regular
   unlock; persist it once. It must not be sold or appear as the regular next
   reward, and must not change the regular collection denominator. No runtime
   digits or title overlay are part of the effect.
2. **Share the timing clock.** Existing
   [MatchDay code](https://github.com/markmarley82-cpu/Football-sticker-game/blob/7314cb54a0d315a9d4a8e86afb3701150005428e/src/MatchDay.lua#L775-L907)
   accepts `t`, not the art file's `seconds`. The default slow scaling would
   stretch these poses to 6.54s; don't apply it to this reward. Use the
   3.8s special clock and derive effect cues from the same beat. If the match
   offers a faster path, scale both effect and pose clocks together or use
   the reduced version. Reuse the dressed actual scorer, keep them in the
   camera, and clear transient emitters on skip/replay exit. No stadium cutaway.

## Checked and still to check

Compared 36/36 exact regular keys, in the same order, against v66 source and
its asset manifest; all 36 have nonzero IDs in source (not a CDN check).
Validated 10/10 mapped pose rows and a four-case ownership oracle offline.
No runtime wiring, uploads, Roblox tests, merge or publication. Test 35/36
and 36/36 on a non-tester profile, plus rejoin, distinct custom home/away
scorers, replay and fast/skip. Check timing and phone visibility.
