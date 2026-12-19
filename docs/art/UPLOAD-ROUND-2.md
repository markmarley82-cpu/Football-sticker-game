# Upload list: GPT art round 2 + new crests (branch wire-gpt-art)

20 PNGs. Upload each one as an Image (Creator Hub > Development Items > Decals/Images, under the
game's owner), in this order, and note its asset id. Until an id is filled in, the game keeps the
old look for that picture (plain badge, text LV ribbon, plain bracket, Play Match's header bar...).

All are within Roblox's 1024 x 1024 limit. One GPT file was bigger and has a downscaled copy:
`competition-screens/bracket-desktop.png` is 1280 x 520, so upload
`competition-screens/runtime/bracket-desktop-1024.png` (1024 x 416, Pillow LANCZOS) instead.
The bracket's slot map stays in 1280 px; the game scales it, so the smaller picture lines up the same.

| # | File (upload this) | Size | Goes into |
|---|---|---|---|
| 1 | assets/ui/CRESTS_E.png | 1024 x 1024 | CREST_IMAGES.E in StickerBook and StickerServer (16 clubs) |
| 2 | assets/ui/CRESTS_F.png | 1024 x 1024 | CREST_IMAGES.F in StickerBook and StickerServer (12 clubs) |
| 3 | assets/ui/player-levels/lv1.png | 128 x 128 | SCENE_ART.round2.levels[1] (StickerBook; squad details only, cards show LV 2+) |
| 4 | assets/ui/player-levels/lv2.png | 128 x 128 | SCENE_ART.round2.levels[2] |
| 5 | assets/ui/player-levels/lv3.png | 128 x 128 | SCENE_ART.round2.levels[3] |
| 6 | assets/ui/player-levels/lv4.png | 128 x 128 | SCENE_ART.round2.levels[4] |
| 7 | assets/ui/player-levels/lv5.png | 128 x 128 | SCENE_ART.round2.levels[5] |
| 8 | assets/ui/goal-celebrations/cards/high-kick.png | 512 x 512 | Celebrations.NEW_CARDS["high-kick"] (number) |
| 9 | assets/ui/goal-celebrations/cards/backflip.png | 512 x 512 | Celebrations.NEW_CARDS["backflip"] (number) |
| 10 | assets/ui/competition-screens/cups-header.png | 960 x 128 | SCENE_ART.round2.cupsHeader (CUPS title bar) |
| 11 | assets/ui/competition-screens/server-cup-header.png | 960 x 128 | SCENE_ART.round2.serverCupHeader (SERVER CUP panel bar) |
| 12 | assets/ui/competition-screens/champions-league-header.png | 960 x 128 | SCENE_ART.round2.clHeader (CHAMPIONS LEAGUE title bar) |
| 13 | assets/ui/competition-screens/runtime/bracket-desktop-1024.png | 1024 x 416 | SCENE_ART.round2.bracketDesk |
| 14 | assets/ui/competition-screens/bracket-phone.png | 760 x 390 | SCENE_ART.round2.bracketPhone |
| 15 | assets/ui/competition-screens/final-at-league-arch.png | 1024 x 512 | SCENE_ART.round2.finalArch |
| 16 | assets/ui/competition-screens/winner-confetti.png | 1024 x 512 | SCENE_ART.round2.winner |
| 17 | assets/grounds/trophies/server-cup.png | 512 x 512 | SCENE_ART.round2.trophyCup |
| 18 | assets/grounds/trophies/server-cup-locked.png | 512 x 512 | SCENE_ART.round2.trophyCupLocked |
| 19 | assets/grounds/trophies/champions-league.png | 512 x 512 | SCENE_ART.round2.trophyCL |
| 20 | assets/grounds/trophies/champions-league-locked.png | 512 x 512 | SCENE_ART.round2.trophyCLLocked |

## Filling the ids in (one command)

Put one line per upload in a text file, file name then id (the full path or just the file name;
`rbxassetid://` in front is fine too):

```
CRESTS_E.png 123456789012
CRESTS_F.png 123456789013
lv1.png 123456789014
...
```

Then, from the repo:

```
python3 tools/fill_ids.py --dry-run ids.txt   # shows what it would change
python3 tools/fill_ids.py ids.txt
```

It finds each constant by the `-- upload: <path>` comment on its line in src/*.lua, writes
`"rbxassetid://<id>"` (or the bare number in Celebrations.lua), fills CRESTS_E/F in both
StickerBook and StickerServer, lists any picture still waiting, and writes nothing if a name
doesn't match. Run it again with a new id to replace one. Partial lists are fine.

After filling: put StickerBook (UpdateSourceAsync, it's over 200,000 characters), StickerServer,
Celebrations and Competitions (server change for the winner card) in Studio.

## Not uploaded on purpose

- The four `*-locked.png` celebration cards: the CELEBRATIONS screen greys the normal picture for a
  locked move, and the other 34 moves have no locked pictures, so these two would look different.
- The trophy models and cabinet (`assets/grounds/trophies/*.rbxmx`): no trophy cabinet in the
  grounds yet; only the 2D trophy pictures are used.
- SVG masters, contact sheets, offline previews and `bracket-desktop.png` itself (too big).
- Club mascots (art/club-mascots-collection): not merged, Mark isn't sure about them.
