# Where everything stands (audit, 21 Dec 2026, ~02:00 UTC)

Written by phone Claude for Mark because things were getting hard to follow. Sources: git history, JOBS.md,
CLAUDE.md, docs/qa screenshots and the open GitHub pull requests. Anything not proven by one of those is marked.

## 1. The live game
- The last publish recorded anywhere is **place version 113 (19 Dec)**. Since then the builder has SAVED versions up
  to **v166** (20 Dec 22:47), each "waiting for Mark to press File > Publish". If you have pressed Publish since 19 Dec,
  it wasn't written down, so the live version isn't known from here. Check: Creator Hub > the game > Versions.

## 2. In Studio and checked by the builder (computer board), not published
- Everything up to v166: Mark's 20 Dec batch (faster first match, bigger celebration, kick-off in own half, testers
  free), exploit fixes (loaded, not played through), team talk COUNTER THEM, streak back to 1,000 coins + 6 packs a
  week, top defenders upped, GPT art batch D wired, booking starburst, freestyler tricks, matchday streets.
- 21 Dec builder batch (commit df80e16, saved version not written down): free kick SHOOT playable, coin toss coin,
  the ref has a face, shot/save result pictures held 2.2 s, goal/booking/MOTM cards in today's strip, red SUBS button,
  keeper long ball, fixes to the scout, PLAY hub and duplicates screens (screenshots in docs/qa/scout, docs/qa/play-hub).

## 3. In the code on main, NOT in Studio yet (the builder's next jobs)
| What | Files | Tests |
|---|---|---|
| HALL OF FAME at League Arch (5 boards, photo frames, lights, gold statue) | new src/HallOfFame.lua (ModuleScript, ServerScriptService), StickerServer | 137 checks |
| FRIENDLIES: no XP, gate money only (5-30, by the two clubs' popularity) | StickerServer, StickerBook | fairpay, fixtures, looksshop, playermanager, halloffame |
| ARTWORK GAPS (re-uploads, stall icons, bracket backgrounds, CL trophy, team talk boards, phone shop icons) | builder work | n/a |
| GPT STADIUM MODELS (#64): swap in where they beat what's there | optional | n/a |
| GPT #67 match decisions + #68 coin toss art (merged 21 Dec) | needs your Asset Manager import (folder upload-cointoss), then wiring | n/a |
Whole offline test suite: passes (21 Dec, 01:2x, rc 0).

## 4. Waiting on Mark (answers only you can give)
1. **Publish**: nothing since v113 is recorded as live (see 1).
2. **Coin toss art**: import GPT's coin-toss pictures (folder upload-cointoss) so the builder can wire them.
3. **"Subs option at half time missing"**: the builder saw the SUBS panel on the computer. Where did you see it
   missing: phone? after SKIP? a challenge?
4. ~~"Opposing team should see the goal celebration"~~: answered ("computer team too") and done by the builder at 01:46.
5. **Keeper long ball**: in the code and played, but nobody has watched a keeper get the ball yet. Have a look next play.
6. **GPT**: rounds 14 (last art gaps), 15 (PLAY hub cards), 16 (scout) and 17 (Hall of Fame) are written in
   docs/art/GPT-ART-JOBS.md. You said you'll tell GPT.

## 5. Loose ends found by this audit
- (CHECKED 02:30: every picture in #35, #39-#44 already has a Roblox upload id; the builder took them straight from GPT's
  branches. #38 is a text note. Nothing is missing from the game; the PRs only need merging or closing.)
- **10 GPT pull requests are still open from 19 Dec (#35, #38-#46).** #45 and #46: every file is already in main, so
  they can be closed. #35 and #39: their pictures look like they came in another way (ids are in docs/art), so probably
  closable. #38, #40-#44 (crowd recordings handoff, looks shop previews, chant pictures, 7 header bars, ground upgrade
  previews, the Matchday pack logo): their files aren't in main under the same names, so they may never have been
  used. Needs a proper look before merging or closing.
- (FIXED 02:30: OPEN is now only what's left; finished jobs moved to DONE.) **JOBS.md's OPEN list was ~700 lines** and much of it is finished (20 Dec batch, streets, freestyler, keeper kit,
  streak, defenders, free kicks...) but never moved to DONE; the "IN PROGRESS" bit is from 19 Dec 07:15 and stale.
  That's a big part of why it's hard to follow.
- Fair pay (the coin cut for beating much weaker clubs) no longer does anything since friendlies are gate only; its
  code is still there, unused.
- The offline tests had fallen behind the builder's 21 Dec batch (3 failures). Fixed; all pass now.

## 6. Settled decisions (so they don't come back round)
- Card levels: unchanged (5 levels, +1 a level, LV 5 = +4, cap 99).
- Friendlies: no XP, gate only, scaled by popularity. League/cup fixtures, challenges, cups, CL unchanged.
- Scout: 25 coins a fixture report; 75 coins a prospect; prospects grow and sell for more as they grow.
- Fair play: Robux buys looks only; no countdowns or pressure.
