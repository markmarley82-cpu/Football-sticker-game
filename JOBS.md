# Jobs for Claude Code (the builder)

Mark (19 Dec 2026): Claude Code on his PC builds the game. The Claude he talks to on his phone
passes his instructions on by adding them here. Mark wants the builder to get on with them
straight away: no questions, no "shall I?", no waiting for "go".

## How this works
- Check this file at the start of every session, after every job, and every 15 minutes or so
  while idle (`git fetch` then read `origin/main:JOBS.md`).
- Do the jobs under OPEN in order, top first. When one is done, move it to DONE with the date,
  what changed, what was checked in Studio (with numbers / screenshots) and what wasn't.
  Commit and push straight away so the phone Claude can see it.
- Don't stop to ask Mark anything. If something is unclear, take the most sensible reading, say
  which reading you took in the DONE note, and carry on.
- Only these still need Mark himself:
  1. Publishing the game. Do everything up to it, then tell him it's ready. Never publish
     without his OK.
  2. Roblox's "Would you like to import the selected files?" Confirm box on uploads. Queue the
     files, then tell him it's waiting.
- Only one Claude touches Studio and the game code: you. The phone Claude only edits this
  file (and docs/art/GPT-ART-JOBS.md for ChatGPT's art jobs).

## OPEN

1. **Merge `origin/kits-and-badges` into main** (from the phone Claude, 19 Dec 05:00).
   It's main (4dfdcd7) plus:
   - ChatGPT's PR #28: Kit Studio 36 -> 72 patterns (home, away, keeper; no cost).
   - ChatGPT's PR #29: seven club-style badge presets and new emblems (31 in the editor).
   - The Season screen's old DAILY CHALLENGE retired (Season.daily no longer pays; the panel is
     now DAILY MISSIONS with a SEE TODAY'S MISSIONS button; tests/testcareer updated).
   Offline Luau tests on that branch all pass: badges, cards, testcareer, roster (95 clubs),
   packtiers, legendpack, testgrounds (these also cover your team-kits / LEGEND change).
   Then: upload the 9 pictures in assets/ui/custom-crest/ with Asset Manager (Mark presses
   Confirm), fill their ids in BadgeDesigner, and check in Studio: Kit Studio's 72 patterns,
   the badge editor and the seven presets, Season's DAILY MISSIONS button.
2. **Fair games: less pay for beating weaker teams** (Mark, by voice, 19 Dec 05:10): "the better
   your team is, the less coins you get for winning against lower teams. So you can't stay at the
   same level. You have to go up to the new levels that match your team. So it's more fair games."
   Right now a win pays the same (10 + 30 + 5 a goal) whoever you beat, so the boys farm the wee clubs.
   - Mark agreed (05:11): go by TEAM RATING, not by division (fairer). The Season divisions stay as the ladder.
   - Scale the match coins (win bonus and goal coins; keep the 10 for playing) by the gap between the
     opponent's rating and your team's rating at kick-off (the same strength() numbers GIANT KILLER uses).
     Suggested: opponent within 5 below you or better = full pay; each point weaker beyond that takes 6%
     off; floor 20% (never zero). Beating a stronger team pays a bit more (+3% a point above you, up to +50%).
     Put the numbers in one table at the top of StickerServer so they're easy to tune.
   - Make it obvious, not hidden: on the PLAY MATCH list show what a win would pay against each club
     (e.g. "WIN +72" in green, "WIN +12" in grey) and mark the clubs that are a fair match for your team
     ("GOOD MATCH" around your level). Full-time card line when pay was cut: "Easy win: Rangerz are well
     below your team, so only 12 coins. Try a club nearer your level!"
   - Only normal matches vs league clubs. Derbies, cups, CL, missions, achievements, streak and free packs
     unchanged. Gate money unchanged.
   - Fair play rule still holds: no pop-ups, no countdowns; it's just pay.
   - Offline tests for the pay table (edges, floor, bonus cap) and a few real matches through the server;
     Studio check of the PLAY MATCH list (computer + phone simulator) and the full-time line.
3. **Silver and Gold pack art**: when ChatGPT's Round 4 branch arrives (art/...), upload and wire
   it (SILVER_PACK_IMAGE / GOLD_PACK_IMAGE and PACK_ART in StickerBook; the tint then switches off).
4. **Achievement badges**: when ChatGPT's Round 5 arrives, upload and wire the icons (AchUI.badge).
5. **Crest sheet G**: when ChatGPT's Round 6 arrives (16 lower-league clubs), upload and set
   CREST_IMAGES.G in StickerBook and StickerServer.
6. When 1 and 2 are done: one full Studio play-through of the whole update (new save: Create Your Club,
   YOUR PLAYER, tutorial, a match with choices/cards/MOTM, a pack in the world, missions,
   achievements, market), screenshots, then tell Mark it's ready to publish.

## DONE
(nothing yet)
